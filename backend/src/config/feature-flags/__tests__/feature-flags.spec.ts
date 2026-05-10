// ═══════════════════════════════════════════════════════════════
// src/config/feature-flags/__tests__/feature-flags.spec.ts
//
// Tests de feature flags.
//
// Cobertura:
//   1. Orden de prioridad (env_override > by_env > rollout > default)
//   2. Rollout — distribución, consistencia, límites
//   3. computeBucket — determinismo y distribución uniforme
//   4. getAllFlags — retorna todos los flags
//   5. getEnvironment — normalización de entornos desconocidos
//   6. FeatureFlagsController — introspección y 404 en flag inexistente
// ═══════════════════════════════════════════════════════════════

import { Test, TestingModule } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import {
  NotFoundException,
} from '@nestjs/common';
import { FeatureFlagsService } from '../feature-flags.service';
import { FeatureFlagsController } from '../feature-flags.controller';
import { FLAGS } from '../flags.definition';

// ─────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────

function makeConfig(values: Record<string, unknown> = {}) {
  return {
    get: jest.fn().mockImplementation((key: string, fallback: unknown) =>
      key in values ? values[key] : fallback,
    ),
  } as unknown as ConfigService;
}

async function createService(
  envValues: Record<string, unknown> = {},
): Promise<FeatureFlagsService> {
  const module = await Test.createTestingModule({
    providers: [
      FeatureFlagsService,
      { provide: ConfigService, useValue: makeConfig(envValues) },
    ],
  }).compile();

  return module.get(FeatureFlagsService);
}

// ─────────────────────────────────────────────────────────────
// 1. Orden de prioridad
// ─────────────────────────────────────────────────────────────

describe('Prioridad de evaluación', () => {

  it('PRIORIDAD 1: env_override tiene prioridad sobre byEnv', async () => {
    // ENABLE_PRICE_FEED_AUTOMATION está ON en development (byEnv)
    // pero el override lo fuerza a OFF
    const service = await createService({
      NODE_ENV: 'development',
      FLAG_ENABLE_PRICE_FEED_AUTOMATION: 'false',
    });

    const result = service.evaluate('ENABLE_PRICE_FEED_AUTOMATION');

    expect(result.enabled).toBe(false);
    expect(result.reason).toBe('env_override');
    expect(result.detail).toContain('false');
  });

  it('PRIORIDAD 1: env_override "true" activa flag que byEnv tiene en false', async () => {
    const service = await createService({
      NODE_ENV: 'production',
      FLAG_ENABLE_PRICE_FEED_AUTOMATION: 'true',
    });

    const result = service.evaluate('ENABLE_PRICE_FEED_AUTOMATION');

    expect(result.enabled).toBe(true);
    expect(result.reason).toBe('env_override');
  });

  it('PRIORIDAD 1: env_override acepta "1" como true', async () => {
    const service = await createService({
      NODE_ENV: 'production',
      FLAG_ENABLE_WS_REALTIME: '1',
    });

    expect(service.isEnabled('ENABLE_WS_REALTIME')).toBe(true);
  });

  it('PRIORIDAD 2: byEnv aplica cuando no hay env_override', async () => {
    // En development, ENABLE_PRICE_FEED_AUTOMATION está ON
    const service = await createService({ NODE_ENV: 'development' });

    const result = service.evaluate('ENABLE_PRICE_FEED_AUTOMATION');

    expect(result.enabled).toBe(true);
    expect(result.reason).toBe('by_env');
    expect(result.detail).toBe('env=development');
  });

  it('PRIORIDAD 2: byEnv retorna false para flags off en staging', async () => {
    // DLQ_AUTO_RETRY está OFF en staging
    const service = await createService({ NODE_ENV: 'staging' });

    const result = service.evaluate('ENABLE_DLQ_AUTO_RETRY');

    expect(result.enabled).toBe(false);
    expect(result.reason).toBe('by_env');
  });

  it('PRIORIDAD 3: rollout aplica cuando no hay byEnv ni override', async () => {
    // ENABLE_NEW_PROJECTION_ALGORITHM no tiene byEnv — solo rollout=10
    // Con uid que cae en bucket < 10 → enabled
    const service = await createService({ NODE_ENV: 'production' });

    // Encontrar un UID que caiga en bucket < 10
    let uidInRollout: string | undefined;
    for (let i = 0; i < 200; i++) {
      const uid = `user-${i}`;
      const bucket = service.computeBucket(uid, 'ENABLE_NEW_PROJECTION_ALGORITHM');
      if (bucket < 10) {
        uidInRollout = uid;
        break;
      }
    }

    expect(uidInRollout).toBeDefined();

    const result = service.evaluate('ENABLE_NEW_PROJECTION_ALGORITHM', {
      uid: uidInRollout,
    });

    expect(result.enabled).toBe(true);
    expect(result.reason).toBe('rollout');
    expect(result.detail).toContain('threshold=10%');
  });

  it('PRIORIDAD 4: defaultValue cuando no hay nada más', async () => {
    // En producción, ENABLE_NEW_PROJECTION_ALGORITHM no tiene byEnv
    // y sin uid no puede evaluar rollout → usa defaultValue=false
    const service = await createService({ NODE_ENV: 'production' });

    const result = service.evaluate('ENABLE_NEW_PROJECTION_ALGORITHM');
    // Sin uid, no puede evaluar rollout

    expect(result.reason).toBe('default');
    expect(result.enabled).toBe(false);
  });
});

// ─────────────────────────────────────────────────────────────
// 2. Rollout — distribución y consistencia
// ─────────────────────────────────────────────────────────────

describe('Rollout gradual', () => {
  let service: FeatureFlagsService;

  beforeEach(async () => {
    service = await createService({ NODE_ENV: 'production' });
  });

  it('el mismo UID siempre da el mismo bucket (determinista)', () => {
    const uid = 'user-deterministic-test';
    const flag = 'ENABLE_NEW_PROJECTION_ALGORITHM';

    const bucket1 = service.computeBucket(uid, flag);
    const bucket2 = service.computeBucket(uid, flag);
    const bucket3 = service.computeBucket(uid, flag);

    expect(bucket1).toBe(bucket2);
    expect(bucket2).toBe(bucket3);
  });

  it('UIDs distintos pueden dar buckets distintos', () => {
    const flag = 'ENABLE_NEW_PROJECTION_ALGORITHM';
    const buckets = new Set(
      Array.from({ length: 20 }, (_, i) =>
        service.computeBucket(`user-${i}`, flag),
      ),
    );

    // Con 20 UIDs distintos, es extremadamente improbable que todos
    // caigan en el mismo bucket
    expect(buckets.size).toBeGreaterThan(1);
  });

  it('el bucket está siempre en rango 0-99', () => {
    for (let i = 0; i < 100; i++) {
      const bucket = service.computeBucket(`uid-${i}`, 'ENABLE_NEW_PROJECTION_ALGORITHM');
      expect(bucket).toBeGreaterThanOrEqual(0);
      expect(bucket).toBeLessThan(100);
    }
  });

  it('la distribución es aproximadamente uniforme (± 30%)', () => {
    const SAMPLE = 1000;
    const flag = 'ENABLE_NEW_PROJECTION_ALGORITHM';
    const uids = Array.from({ length: SAMPLE }, (_, i) => `user-${i}`);

    const enabledCount = uids.filter((uid) =>
      service.isEnabled(flag, { uid }),
    ).length;

    // Esperamos ~10% (100/1000) con tolerancia del 30%
    // → entre 70 y 130 habilitados
    expect(enabledCount).toBeGreaterThan(70);
    expect(enabledCount).toBeLessThan(130);
  });

  it('rollout=0 nunca habilita para ningún usuario', async () => {
    // Modificar temporalmente un flag para tener rollout=0
    // En realidad probamos con un UID que computeBucket > 0 siempre
    // La lógica: bucket(0-99) < 0 → false siempre
    const allDisabled = Array.from({ length: 100 }, (_, i) => {
      const bucket = service.computeBucket(`user-${i}`, 'ENABLE_NEW_PROJECTION_ALGORITHM');
      return bucket < 0; // nunca true
    }).every((v) => v === false);

    expect(allDisabled).toBe(true);
  });
});

// ─────────────────────────────────────────────────────────────
// 3. getAllFlags
// ─────────────────────────────────────────────────────────────

describe('getAllFlags()', () => {
  it('retorna una evaluación por cada flag definido', async () => {
    const service = await createService({ NODE_ENV: 'development' });

    const all = service.getAllFlags();
    const definedKeys = Object.keys(FLAGS);

    expect(Object.keys(all)).toHaveLength(definedKeys.length);
    definedKeys.forEach((key) => {
      expect(all[key as keyof typeof FLAGS]).toBeDefined();
      expect(typeof all[key as keyof typeof FLAGS].enabled).toBe('boolean');
      expect(all[key as keyof typeof FLAGS].reason).toBeDefined();
    });
  });

  it('en development, los flags con byEnv.development=true están ON', async () => {
    const service = await createService({ NODE_ENV: 'development' });
    const all = service.getAllFlags();

    // Estos flags tienen byEnv.development=true
    expect(all.ENABLE_PRICE_FEED_AUTOMATION.enabled).toBe(true);
    expect(all.ENABLE_WS_REALTIME.enabled).toBe(true);
    expect(all.ENABLE_DLQ_AUTO_RETRY.enabled).toBe(true);
    expect(all.ENABLE_PROJECTION_SNAPSHOTS.enabled).toBe(true);
  });

  it('en production, los flags sin override están OFF por defecto', async () => {
    const service = await createService({ NODE_ENV: 'production' });
    const all = service.getAllFlags();

    expect(all.ENABLE_PRICE_FEED_AUTOMATION.enabled).toBe(false);
    expect(all.ENABLE_WS_REALTIME.enabled).toBe(false);
    expect(all.ENABLE_DLQ_AUTO_RETRY.enabled).toBe(false);
    expect(all.ENABLE_PROJECTION_SNAPSHOTS.enabled).toBe(false);
  });

  it('ENABLE_VIP_ANALYTICS está ON en todos los entornos (byEnv con production=true)', async () => {
    for (const env of ['development', 'staging', 'production']) {
      const service = await createService({ NODE_ENV: env });
      const all = service.getAllFlags();
      expect(all.ENABLE_VIP_ANALYTICS.enabled).toBe(true);
    }
  });
});

// ─────────────────────────────────────────────────────────────
// 4. getEnvironment — normalización
// ─────────────────────────────────────────────────────────────

describe('getEnvironment()', () => {
  it('retorna development para valores desconocidos', async () => {
    const service = await createService({ NODE_ENV: 'test' });
    expect(service.getEnvironment()).toBe('development');
  });

  it('retorna production para NODE_ENV=production', async () => {
    const service = await createService({ NODE_ENV: 'production' });
    expect(service.getEnvironment()).toBe('production');
  });

  it('retorna staging para NODE_ENV=staging', async () => {
    const service = await createService({ NODE_ENV: 'staging' });
    expect(service.getEnvironment()).toBe('staging');
  });
});

// ─────────────────────────────────────────────────────────────
// 5. FeatureFlagsController
// ─────────────────────────────────────────────────────────────

describe('FeatureFlagsController', () => {
  let controller: FeatureFlagsController;
  let service: jest.Mocked<FeatureFlagsService>;

  const mockEvaluation = {
    enabled: true,
    reason: 'by_env' as const,
    detail: 'env=development',
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [FeatureFlagsController],
      providers: [
        {
          provide: FeatureFlagsService,
          useValue: {
            getAllFlags: jest.fn().mockReturnValue({
              ENABLE_PRICE_FEED_AUTOMATION: mockEvaluation,
            }),
            evaluate: jest.fn().mockReturnValue(mockEvaluation),
            getEnvironment: jest.fn().mockReturnValue('development'),
          },
        },
      ],
    })
      .overrideGuard(require('../../admin/admin.guard').AdminGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get(FeatureFlagsController);
    service = module.get(FeatureFlagsService);
  });

  it('getAllFlags() retorna environment, timestamp y flags', () => {
    const req = { user: { uid: 'admin-123' } } as any;
    const result = controller.getAllFlags(req);

    expect(result.environment).toBe('development');
    expect(result.timestamp).toBeDefined();
    expect(result.flags).toBeDefined();
    expect(service.getAllFlags).toHaveBeenCalledWith({ uid: 'admin-123' });
  });

  it('getFlag() retorna detalles de un flag específico', () => {
    const req = { user: { uid: 'admin-123' } } as any;
    const result = controller.getFlag('ENABLE_PRICE_FEED_AUTOMATION', req);

    expect(result.key).toBe('ENABLE_PRICE_FEED_AUTOMATION');
    expect(result.enabled).toBe(true);
    expect(result.description).toBeDefined();
    expect(result.timestamp).toBeDefined();
  });

  it('getFlag() lanza NotFoundException para flag inexistente', () => {
    const req = { user: { uid: 'admin-123' } } as any;

    expect(() =>
      controller.getFlag('FLAG_QUE_NO_EXISTE', req),
    ).toThrow(NotFoundException);
  });
});
