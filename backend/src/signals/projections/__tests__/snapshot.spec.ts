// ═══════════════════════════════════════════════════════════════
// src/signals/projections/__tests__/snapshot.spec.ts
//
// Tests del sistema de snapshots.
// Redis mockeado con jest — sin conexión real.
//
// Cobertura:
//   1. Helpers puros (shouldSnapshot, buildSnapshotKey, extractVersion)
//   2. SnapshotService.get()     — hit, miss, Redis caído, TTL expirado
//   3. SnapshotService.save()    — éxito, Redis caído
//   4. SnapshotService.invalidate() — borra todas las versiones
//   5. SnapshotService.buildReplayContext() — los 4 escenarios
//   6. shouldCreateSnapshot()    — intervalos correctos
// ═══════════════════════════════════════════════════════════════

import { Test, TestingModule } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import {
  shouldSnapshot,
  buildSnapshotKey,
  buildSnapshotPattern,
  ProjectionSnapshot,
  DEFAULT_SNAPSHOT_CONFIG,
} from '../snapshot.types';
import { SnapshotService } from '../snapshot.service';
import { REDIS_CLIENT } from '../../../shared/redis/redis.tokens';

// ─────────────────────────────────────────────────────────────
// Mock de Redis — controlamos cada comando individualmente
// ─────────────────────────────────────────────────────────────

const mockRedis = {
  get: jest.fn(),
  setex: jest.fn(),
  del: jest.fn(),
  scan: jest.fn(),
};

// ConfigService que devuelve los valores por defecto
const mockConfig = {
  get: jest.fn().mockImplementation((key: string, fallback: unknown) => fallback),
};

// ─────────────────────────────────────────────────────────────
// Helpers de test
// ─────────────────────────────────────────────────────────────

function makeSnapshot(overrides: Partial<ProjectionSnapshot> = {}): ProjectionSnapshot {
  return {
    signalId: 'sig-001',
    version: 50,
    state: { id: 'sig-001', status: 'active', currentTP: 1 },
    createdAt: new Date('2026-01-01T10:00:00Z').toISOString(),
    ttlSeconds: 3600,
    ...overrides,
  };
}

function makeEvents(count: number): Array<{ version: number }> {
  return Array.from({ length: count }, (_, i) => ({ version: i + 1 }));
}

// SCAN siempre retorna cursor '0' (una sola iteración) en tests
function mockScanReturning(keys: string[]): void {
  mockRedis.scan.mockResolvedValue(['0', keys]);
}

// ─────────────────────────────────────────────────────────────
// 1. Helpers puros — sin dependencias externas
// ─────────────────────────────────────────────────────────────

describe('shouldSnapshot (helper puro)', () => {
  const interval = 50;

  it('retorna true en exactamente el intervalo', () => {
    expect(shouldSnapshot(50, interval)).toBe(true);
    expect(shouldSnapshot(100, interval)).toBe(true);
    expect(shouldSnapshot(150, interval)).toBe(true);
  });

  it('retorna false fuera del intervalo', () => {
    expect(shouldSnapshot(1, interval)).toBe(false);
    expect(shouldSnapshot(49, interval)).toBe(false);
    expect(shouldSnapshot(51, interval)).toBe(false);
    expect(shouldSnapshot(99, interval)).toBe(false);
  });

  it('retorna false con 0 eventos', () => {
    expect(shouldSnapshot(0, interval)).toBe(false);
  });

  it('funciona con cualquier intervalo', () => {
    expect(shouldSnapshot(10, 10)).toBe(true);
    expect(shouldSnapshot(25, 25)).toBe(true);
    expect(shouldSnapshot(24, 25)).toBe(false);
  });
});

describe('buildSnapshotKey', () => {
  it('construye la clave con el formato correcto', () => {
    expect(buildSnapshotKey('snap:sig', 'sig-001', 50)).toBe('snap:sig:sig-001:50');
  });

  it('maneja IDs con guiones y números', () => {
    expect(buildSnapshotKey('snap:sig', 'signal-abc-123', 100)).toBe(
      'snap:sig:signal-abc-123:100',
    );
  });
});

describe('buildSnapshotPattern', () => {
  it('construye el patrón de búsqueda con wildcard', () => {
    expect(buildSnapshotPattern('snap:sig', 'sig-001')).toBe('snap:sig:sig-001:*');
  });
});

// ─────────────────────────────────────────────────────────────
// Setup del módulo para tests de SnapshotService
// ─────────────────────────────────────────────────────────────

async function createTestModule(): Promise<SnapshotService> {
  const module: TestingModule = await Test.createTestingModule({
    providers: [
      SnapshotService,
      { provide: REDIS_CLIENT, useValue: mockRedis },
      { provide: ConfigService, useValue: mockConfig },
    ],
  }).compile();

  return module.get<SnapshotService>(SnapshotService);
}

// ─────────────────────────────────────────────────────────────
// 2. SnapshotService.get()
// ─────────────────────────────────────────────────────────────

describe('SnapshotService.get()', () => {
  let service: SnapshotService;

  beforeEach(async () => {
    service = await createTestModule();
    jest.clearAllMocks();
  });

  it('retorna null si no hay claves en Redis (miss)', async () => {
    mockScanReturning([]);

    const result = await service.get('sig-001');

    expect(result).toBeNull();
    expect(mockRedis.get).not.toHaveBeenCalled();
  });

  it('retorna el snapshot si la clave existe (hit)', async () => {
    const snapshot = makeSnapshot({ version: 50 });
    mockScanReturning(['snap:sig:sig-001:50']);
    mockRedis.get.mockResolvedValue(JSON.stringify(snapshot));

    const result = await service.get('sig-001');

    expect(result).not.toBeNull();
    expect(result!.version).toBe(50);
    expect(result!.state).toEqual(snapshot.state);
  });

  it('retorna el snapshot de mayor versión cuando hay varias claves', async () => {
    const snapshot100 = makeSnapshot({ version: 100 });
    mockScanReturning([
      'snap:sig:sig-001:50',
      'snap:sig:sig-001:100',
      'snap:sig:sig-001:150',
    ]);
    // Simular que el GET retorna el de v150
    const snapshot150 = makeSnapshot({ version: 150 });
    mockRedis.get.mockResolvedValue(JSON.stringify(snapshot150));

    const result = await service.get('sig-001');

    // Debe pedir la clave con versión más alta
    expect(mockRedis.get).toHaveBeenCalledWith('snap:sig:sig-001:150');
    expect(result!.version).toBe(150);
  });

  it('retorna null si la clave expiró entre SCAN y GET (race condition de TTL)', async () => {
    mockScanReturning(['snap:sig:sig-001:50']);
    mockRedis.get.mockResolvedValue(null); // Clave ya expiró

    const result = await service.get('sig-001');

    expect(result).toBeNull();
  });

  it('retorna null si Redis lanza error — sin propagar excepción', async () => {
    mockRedis.scan.mockRejectedValue(new Error('Redis connection refused'));

    const result = await service.get('sig-001');

    // El error se traga silenciosamente — nunca llega al caller
    expect(result).toBeNull();
  });

  it('retorna null si el JSON en Redis está corrupto', async () => {
    mockScanReturning(['snap:sig:sig-001:50']);
    mockRedis.get.mockResolvedValue('this is not valid JSON {{{');

    const result = await service.get('sig-001');

    expect(result).toBeNull();
  });
});

// ─────────────────────────────────────────────────────────────
// 3. SnapshotService.save()
// ─────────────────────────────────────────────────────────────

describe('SnapshotService.save()', () => {
  let service: SnapshotService;

  beforeEach(async () => {
    service = await createTestModule();
    jest.clearAllMocks();
  });

  it('llama SETEX con la clave correcta y TTL configurado', async () => {
    mockRedis.setex.mockResolvedValue('OK');
    const state = { id: 'sig-001', status: 'active' };

    await service.save('sig-001', state, 50);

    expect(mockRedis.setex).toHaveBeenCalledWith(
      'snap:sig:sig-001:50',      // clave con versión
      3600,                        // TTL por defecto
      expect.stringContaining('"version":50'), // JSON que incluye versión
    );
  });

  it('el JSON guardado incluye todos los campos del snapshot', async () => {
    mockRedis.setex.mockResolvedValue('OK');
    const state = { id: 'sig-001', status: 'in_profit', currentTP: 2 };

    await service.save('sig-001', state, 100);

    const [, , rawJson] = mockRedis.setex.mock.calls[0];
    const parsed = JSON.parse(rawJson) as ProjectionSnapshot;

    expect(parsed.signalId).toBe('sig-001');
    expect(parsed.version).toBe(100);
    expect(parsed.state).toEqual(state);
    expect(parsed.createdAt).toBeDefined();
    expect(parsed.ttlSeconds).toBe(3600);
  });

  it('lanza error si Redis falla (para que el caller haga .catch())', async () => {
    mockRedis.setex.mockRejectedValue(new Error('Out of memory'));

    await expect(service.save('sig-001', {}, 50)).rejects.toThrow('Out of memory');
  });
});

// ─────────────────────────────────────────────────────────────
// 4. SnapshotService.invalidate()
// ─────────────────────────────────────────────────────────────

describe('SnapshotService.invalidate()', () => {
  let service: SnapshotService;

  beforeEach(async () => {
    service = await createTestModule();
    jest.clearAllMocks();
  });

  it('borra todas las claves de la señal con un solo DEL', async () => {
    mockScanReturning([
      'snap:sig:sig-001:50',
      'snap:sig:sig-001:100',
      'snap:sig:sig-001:150',
    ]);
    mockRedis.del.mockResolvedValue(3);

    await service.invalidate('sig-001');

    expect(mockRedis.del).toHaveBeenCalledWith(
      'snap:sig:sig-001:50',
      'snap:sig:sig-001:100',
      'snap:sig:sig-001:150',
    );
  });

  it('no llama DEL si no hay claves que invalidar', async () => {
    mockScanReturning([]);

    await service.invalidate('sig-001');

    expect(mockRedis.del).not.toHaveBeenCalled();
  });

  it('no propaga error si Redis falla durante invalidación', async () => {
    mockRedis.scan.mockRejectedValue(new Error('Timeout'));

    // No debe lanzar excepción
    await expect(service.invalidate('sig-001')).resolves.toBeUndefined();
  });
});

// ─────────────────────────────────────────────────────────────
// 5. SnapshotService.buildReplayContext()
// ─────────────────────────────────────────────────────────────

describe('SnapshotService.buildReplayContext()', () => {
  let service: SnapshotService;

  beforeEach(async () => {
    service = await createTestModule();
    jest.clearAllMocks();
  });

  it('Escenario A: sin snapshot → replay desde cero', async () => {
    mockScanReturning([]); // Sin snapshot

    const events = makeEvents(30);
    const ctx = await service.buildReplayContext('sig-001', events);

    expect(ctx.snapshotUsed).toBe(false);
    expect(ctx.fromVersion).toBe(0);
    expect(ctx.baseState).toEqual({});
  });

  it('Escenario B: snapshot v50 + 10 eventos más → replay solo 10', async () => {
    const snapshot = makeSnapshot({ version: 50, state: { status: 'active' } });
    mockScanReturning(['snap:sig:sig-001:50']);
    mockRedis.get.mockResolvedValue(JSON.stringify(snapshot));

    const events = makeEvents(60); // eventos v1..v60
    const ctx = await service.buildReplayContext('sig-001', events);

    expect(ctx.snapshotUsed).toBe(true);
    expect(ctx.fromVersion).toBe(50);
    expect(ctx.baseState).toEqual({ status: 'active' });

    // El caller debe filtrar eventos con version > 50 → quedan 10
    const remainingEvents = events.filter((e) => e.version > ctx.fromVersion);
    expect(remainingEvents).toHaveLength(10);
  });

  it('Escenario C: snapshot más nuevo que todos los eventos → sin replay', async () => {
    // Caso raro: snapshot v100 pero solo tenemos eventos hasta v80
    const snapshot = makeSnapshot({ version: 100, state: { status: 'closed_profit' } });
    mockScanReturning(['snap:sig:sig-001:100']);
    mockRedis.get.mockResolvedValue(JSON.stringify(snapshot));

    const events = makeEvents(80); // solo hasta v80
    const ctx = await service.buildReplayContext('sig-001', events);

    expect(ctx.snapshotUsed).toBe(true);
    expect(ctx.fromVersion).toBe(100);

    // No hay eventos que aplicar
    const remaining = events.filter((e) => e.version > ctx.fromVersion);
    expect(remaining).toHaveLength(0);
  });

  it('Escenario D: Redis caído → fallback a replay completo sin crash', async () => {
    mockRedis.scan.mockRejectedValue(new Error('Connection refused'));

    const events = makeEvents(200);
    const ctx = await service.buildReplayContext('sig-001', events);

    // Debe funcionar como si no hubiera snapshot
    expect(ctx.snapshotUsed).toBe(false);
    expect(ctx.fromVersion).toBe(0);
    expect(ctx.baseState).toEqual({});
  });
});

// ─────────────────────────────────────────────────────────────
// 6. shouldCreateSnapshot()
// ─────────────────────────────────────────────────────────────

describe('SnapshotService.shouldCreateSnapshot()', () => {
  let service: SnapshotService;

  beforeEach(async () => {
    service = await createTestModule();
  });

  it('retorna true en múltiplos de 50 (intervalo por defecto)', () => {
    expect(service.shouldCreateSnapshot(50)).toBe(true);
    expect(service.shouldCreateSnapshot(100)).toBe(true);
    expect(service.shouldCreateSnapshot(200)).toBe(true);
  });

  it('retorna false en no-múltiplos de 50', () => {
    expect(service.shouldCreateSnapshot(1)).toBe(false);
    expect(service.shouldCreateSnapshot(49)).toBe(false);
    expect(service.shouldCreateSnapshot(51)).toBe(false);
    expect(service.shouldCreateSnapshot(99)).toBe(false);
  });

  it('retorna false con 0 eventos', () => {
    expect(service.shouldCreateSnapshot(0)).toBe(false);
  });
});
