// ═══════════════════════════════════════════════════════════════
// src/signals/dlq/__tests__/dlq.spec.ts
//
// Tests unitarios del Dead Letter Queue.
// Mockean Firebase Admin SDK — sin conexión real a Firestore.
//
// Cobertura:
//   - Helpers de tipos (calculateNextRetryDelay, nextStatusAfterFailure)
//   - DlqService.moveToDlq() — nuevo registro + idempotencia
//   - DlqService.retryEvent() — success, failure, guards
//   - DlqService.getSummary()
//   - DlqController — rutas y delegación
// ═══════════════════════════════════════════════════════════════

import { Test, TestingModule } from '@nestjs/testing';
import { NotFoundException, ConflictException } from '@nestjs/common';
import {
  DlqRecord,
  DlqStatus,
  calculateNextRetryDelay,
  nextStatusAfterFailure,
  DEFAULT_DLQ_CONFIG,
} from '../dlq.types';
import { DlqService } from '../dlq.service';
import { DlqController } from '../dlq.controller';

// ─────────────────────────────────────────────────────────────
// Mock de Firebase Admin SDK
// ─────────────────────────────────────────────────────────────

// Controlamos el comportamiento de Firestore por test
const mockTransaction = jest.fn();
const mockGet = jest.fn();
const mockSet = jest.fn();
const mockUpdate = jest.fn();
const mockOrderBy = jest.fn();
const mockLimit = jest.fn();
const mockWhere = jest.fn();
const mockCollectionGroupGet = jest.fn();

const mockDocRef = {
  get: mockGet,
  set: mockSet,
  update: mockUpdate,
};

const mockCollection = jest.fn().mockReturnValue({
  doc: jest.fn().mockReturnValue({
    collection: jest.fn().mockReturnValue({
      doc: jest.fn().mockReturnValue(mockDocRef),
      orderBy: mockOrderBy.mockReturnValue({
        limit: mockLimit.mockReturnValue({ get: jest.fn().mockResolvedValue({ docs: [] }) }),
        where: mockWhere.mockReturnValue({
          limit: mockLimit.mockReturnValue({ get: jest.fn().mockResolvedValue({ docs: [] }) }),
        }),
      }),
    }),
  }),
  orderBy: jest.fn(),
});

const mockFirestoreInstance = {
  collection: mockCollection,
  collectionGroup: jest.fn().mockReturnValue({
    get: mockCollectionGroupGet,
  }),
  runTransaction: mockTransaction,
};

jest.mock('firebase-admin', () => ({
  firestore: jest.fn(() => mockFirestoreInstance),
  apps: [{ name: '[DEFAULT]' }],
}));

// Hacer Timestamp.fromDate no explotar
const admin = require('firebase-admin');
admin.firestore.Timestamp = {
  fromDate: (d: Date) => ({ toDate: () => d, _isTimestamp: true }),
};
admin.firestore.FieldValue = {
  serverTimestamp: () => ({ _isFieldValue: true }),
};

// ─────────────────────────────────────────────────────────────
// Helpers de test
// ─────────────────────────────────────────────────────────────

function makeEvent(overrides: Partial<{
  id: string;
  signalId: string;
  type: string;
  version: number;
}> = {}) {
  return {
    id: overrides.id ?? 'evt-001',
    signalId: overrides.signalId ?? 'sig-001',
    type: overrides.type ?? 'TP_HIT',
    data: { price: 1.2050 },
    createdAt: new Date('2026-01-01T10:00:00Z'),
    createdBy: 'system',
    version: overrides.version ?? 1,
  };
}

function makeFirestoreDlqRecord(overrides: Partial<DlqRecord> = {}): Record<string, unknown> {
  const now = new Date();
  return {
    id: 'evt-001',
    signalId: 'sig-001',
    originalEvent: {
      id: 'evt-001',
      signalId: 'sig-001',
      type: 'TP_HIT',
      data: {},
      createdAt: now.toISOString(),
      createdBy: 'system',
      version: 1,
    },
    status: 'pending',
    retryCount: 0,
    maxRetries: 3,
    error: {
      message: 'Projection failed',
      at: { toDate: () => now, _isTimestamp: true },
    },
    nextRetryAt: { toDate: () => new Date(Date.now() + 30_000), _isTimestamp: true },
    lastRetryAt: null,
    ...overrides,
  };
}

// ─────────────────────────────────────────────────────────────
// 1. Tests de helpers de tipos (sin dependencias externas)
// ─────────────────────────────────────────────────────────────

describe('calculateNextRetryDelay', () => {
  it('retorna baseDelay en el primer intento (retryCount=0)', () => {
    expect(calculateNextRetryDelay(0, DEFAULT_DLQ_CONFIG)).toBe(30_000);
  });

  it('aplica backoff exponencial correctamente', () => {
    expect(calculateNextRetryDelay(1, DEFAULT_DLQ_CONFIG)).toBe(60_000);
    expect(calculateNextRetryDelay(2, DEFAULT_DLQ_CONFIG)).toBe(120_000);
    expect(calculateNextRetryDelay(3, DEFAULT_DLQ_CONFIG)).toBe(240_000);
  });

  it('respeta config personalizada', () => {
    const config = { maxRetries: 5, baseRetryDelayMs: 10_000, backoffMultiplier: 3 };
    expect(calculateNextRetryDelay(0, config)).toBe(10_000);
    expect(calculateNextRetryDelay(1, config)).toBe(30_000);
    expect(calculateNextRetryDelay(2, config)).toBe(90_000);
  });
});

describe('nextStatusAfterFailure', () => {
  it('retorna pending si quedan intentos', () => {
    expect(nextStatusAfterFailure(1, 3)).toBe('pending');
    expect(nextStatusAfterFailure(2, 3)).toBe('pending');
  });

  it('retorna exhausted cuando retryCount >= maxRetries', () => {
    expect(nextStatusAfterFailure(3, 3)).toBe('exhausted');
    expect(nextStatusAfterFailure(5, 3)).toBe('exhausted');
  });
});

// ─────────────────────────────────────────────────────────────
// 2. DlqService — moveToDlq
// ─────────────────────────────────────────────────────────────

describe('DlqService.moveToDlq', () => {
  let service: DlqService;

  beforeEach(() => {
    service = new DlqService();
    jest.clearAllMocks();
  });

  it('crea un nuevo registro DLQ cuando el evento no existe', async () => {
    // Simular que el documento no existe
    mockTransaction.mockImplementation(async (fn: Function) => {
      const tx = {
        get: jest.fn().mockResolvedValue({ exists: false }),
        set: jest.fn(),
        update: jest.fn(),
      };
      return fn(tx);
    });

    const event = makeEvent();
    const error = new Error('Projection failed');

    const result = await service.moveToDlq(event, error, { stage: 'test' });

    expect(result.id).toBe('evt-001');
    expect(result.status).toBe('pending');
    expect(result.retryCount).toBe(0);
    expect(result.error.message).toBe('Projection failed');
    expect(result.context).toEqual({ stage: 'test' });
  });

  it('incrementa retryCount cuando el evento ya existe en DLQ', async () => {
    const existingData = makeFirestoreDlqRecord({ retryCount: 1, status: 'pending' });

    mockTransaction.mockImplementation(async (fn: Function) => {
      const tx = {
        get: jest.fn().mockResolvedValue({ exists: true, data: () => existingData }),
        set: jest.fn(),
        update: jest.fn(),
      };
      return fn(tx);
    });

    const event = makeEvent();
    const error = new Error('Second failure');

    const result = await service.moveToDlq(event, error);

    expect(result.retryCount).toBe(2);
    expect(result.error.message).toBe('Second failure');
  });

  it('pasa a exhausted cuando retryCount alcanza maxRetries', async () => {
    // retryCount actual = 2, maxRetries = 3 → próximo = 3 = exhausted
    const existingData = makeFirestoreDlqRecord({ retryCount: 2, status: 'pending' });

    mockTransaction.mockImplementation(async (fn: Function) => {
      const tx = {
        get: jest.fn().mockResolvedValue({ exists: true, data: () => existingData }),
        set: jest.fn(),
        update: jest.fn(),
      };
      return fn(tx);
    });

    const result = await service.moveToDlq(makeEvent(), new Error('nth failure'));

    expect(result.retryCount).toBe(3);
    expect(result.status).toBe('exhausted');
  });

  it('preserva el error code si está presente', async () => {
    mockTransaction.mockImplementation(async (fn: Function) => {
      const tx = {
        get: jest.fn().mockResolvedValue({ exists: false }),
        set: jest.fn(),
        update: jest.fn(),
      };
      return fn(tx);
    });

    const error = Object.assign(new Error('Firebase error'), { code: 'UNAVAILABLE' });
    const result = await service.moveToDlq(makeEvent(), error);

    expect(result.error.code).toBe('UNAVAILABLE');
  });
});

// ─────────────────────────────────────────────────────────────
// 3. DlqService — retryEvent
// ─────────────────────────────────────────────────────────────

describe('DlqService.retryEvent', () => {
  let service: DlqService;

  beforeEach(() => {
    service = new DlqService();
    jest.clearAllMocks();
  });

  it('lanza NotFoundException si el registro no existe', async () => {
    mockGet.mockResolvedValue({ exists: false });

    await expect(service.retryEvent('sig-001', 'evt-999')).rejects.toThrow(
      NotFoundException,
    );
  });

  it('lanza ConflictException si el evento ya está en status retrying', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({ status: 'retrying' }),
    });

    await expect(service.retryEvent('sig-001', 'evt-001')).rejects.toThrow(
      ConflictException,
    );
  });

  it('retorna resolved=true si ya estaba resuelto', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({ status: 'resolved' }),
    });

    const result = await service.retryEvent('sig-001', 'evt-001');

    expect(result.success).toBe(true);
    expect(result.newStatus).toBe('resolved');
  });

  it('retorna error si está exhausted y force=false', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({ status: 'exhausted' }),
    });

    const result = await service.retryEvent('sig-001', 'evt-001', false);

    expect(result.success).toBe(false);
    expect(result.error).toContain('exhausted');
  });

  it('ejecuta el retry handler y marca como resolved en éxito', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({
        status: 'pending',
        nextRetryAt: { toDate: () => new Date(Date.now() - 1000), _isTimestamp: true } as any,
      }),
    });
    mockUpdate.mockResolvedValue(undefined);

    const mockHandler = jest.fn().mockResolvedValue(undefined);
    service.registerRetryHandler(mockHandler);

    const result = await service.retryEvent('sig-001', 'evt-001');

    expect(mockHandler).toHaveBeenCalledTimes(1);
    expect(result.success).toBe(true);
    expect(result.newStatus).toBe('resolved');
  });

  it('marca como pending y actualiza error si el retry handler falla', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({
        status: 'pending',
        retryCount: 0,
        maxRetries: 3,
        nextRetryAt: { toDate: () => new Date(Date.now() - 1000), _isTimestamp: true } as any,
      }),
    });
    mockUpdate.mockResolvedValue(undefined);

    service.registerRetryHandler(
      jest.fn().mockRejectedValue(new Error('Still broken')),
    );

    const result = await service.retryEvent('sig-001', 'evt-001');

    expect(result.success).toBe(false);
    expect(result.error).toBe('Still broken');
    expect(result.newStatus).toBe('pending'); // retryCount=1 < maxRetries=3
  });

  it('force=true bypasea el backoff y el status exhausted', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({
        status: 'exhausted',
        retryCount: 3,
        maxRetries: 3,
        // nextRetryAt en el futuro — force debe ignorarlo
        nextRetryAt: { toDate: () => new Date(Date.now() + 9999999), _isTimestamp: true } as any,
      }),
    });
    mockUpdate.mockResolvedValue(undefined);

    const mockHandler = jest.fn().mockResolvedValue(undefined);
    service.registerRetryHandler(mockHandler);

    const result = await service.retryEvent('sig-001', 'evt-001', true);

    expect(mockHandler).toHaveBeenCalledTimes(1);
    expect(result.success).toBe(true);
  });

  it('retorna error si no hay retry handler registrado', async () => {
    mockGet.mockResolvedValue({
      exists: true,
      data: () => makeFirestoreDlqRecord({
        status: 'pending',
        nextRetryAt: { toDate: () => new Date(Date.now() - 1000), _isTimestamp: true } as any,
      }),
    });

    // No registramos handler
    const result = await service.retryEvent('sig-001', 'evt-001');

    expect(result.success).toBe(false);
    expect(result.error).toContain('No retry handler');
  });
});

// ─────────────────────────────────────────────────────────────
// 4. DlqService — getSummary
// ─────────────────────────────────────────────────────────────

describe('DlqService.getSummary', () => {
  let service: DlqService;

  beforeEach(() => {
    service = new DlqService();
    jest.clearAllMocks();
  });

  it('agrega correctamente los conteos por status', async () => {
    const now = new Date();
    const older = new Date(Date.now() - 60_000);

    mockCollectionGroupGet.mockResolvedValue({
      size: 4,
      docs: [
        { data: () => ({ status: 'pending', error: { at: { toDate: () => now } } }) },
        { data: () => ({ status: 'pending', error: { at: { toDate: () => older } } }) },
        { data: () => ({ status: 'resolved', error: { at: { toDate: () => now } } }) },
        { data: () => ({ status: 'exhausted', error: { at: { toDate: () => now } } }) },
      ],
    });

    const summary = await service.getSummary();

    expect(summary.total).toBe(4);
    expect(summary.byStatus.pending).toBe(2);
    expect(summary.byStatus.resolved).toBe(1);
    expect(summary.byStatus.exhausted).toBe(1);
    expect(summary.byStatus.retrying).toBe(0);
    // oldestPendingAt debe ser el más antiguo de los pending
    expect(summary.oldestPendingAt?.getTime()).toBeCloseTo(older.getTime(), -2);
  });

  it('retorna summary vacío si no hay registros', async () => {
    mockCollectionGroupGet.mockResolvedValue({ size: 0, docs: [] });

    const summary = await service.getSummary();

    expect(summary.total).toBe(0);
    expect(summary.oldestPendingAt).toBeUndefined();
  });
});

// ─────────────────────────────────────────────────────────────
// 5. DlqController
// ─────────────────────────────────────────────────────────────

describe('DlqController', () => {
  let controller: DlqController;
  let dlqService: jest.Mocked<DlqService>;

  const mockRecord = makeFirestoreDlqRecord() as unknown as DlqRecord;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [DlqController],
      providers: [
        {
          provide: DlqService,
          useValue: {
            getSummary: jest.fn().mockResolvedValue({ total: 1, byStatus: {} }),
            listBySignal: jest.fn().mockResolvedValue([mockRecord]),
            getRecord: jest.fn().mockResolvedValue(mockRecord),
            retryEvent: jest.fn().mockResolvedValue({ success: true, eventId: 'evt-001', signalId: 'sig-001' }),
          },
        },
      ],
    })
      // Desactivar AdminGuard para tests unitarios del controller
      .overrideGuard({ canActivate: () => true } as any)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<DlqController>(DlqController);
    dlqService = module.get(DlqService);
  });

  it('summary() delega a dlqService.getSummary()', async () => {
    const result = await controller.summary();
    expect(dlqService.getSummary).toHaveBeenCalledTimes(1);
    expect(result.total).toBe(1);
  });

  it('listBySignal() pasa signalId y status correctamente', async () => {
    await controller.listBySignal('sig-001', 'pending', '10');
    expect(dlqService.listBySignal).toHaveBeenCalledWith('sig-001', 'pending', 10);
  });

  it('listBySignal() ignora status inválido', async () => {
    await controller.listBySignal('sig-001', 'invalid_status');
    expect(dlqService.listBySignal).toHaveBeenCalledWith('sig-001', undefined, 50);
  });

  it('getRecord() lanza NotFoundException si el registro no existe', async () => {
    dlqService.getRecord.mockResolvedValue(null);
    await expect(controller.getRecord('sig-001', 'evt-999')).rejects.toThrow(NotFoundException);
  });

  it('retry() llama retryEvent con force=false', async () => {
    await controller.retry('sig-001', 'evt-001');
    expect(dlqService.retryEvent).toHaveBeenCalledWith('sig-001', 'evt-001', false);
  });

  it('forceRetry() llama retryEvent con force=true', async () => {
    await controller.forceRetry('sig-001', 'evt-001');
    expect(dlqService.retryEvent).toHaveBeenCalledWith('sig-001', 'evt-001', true);
  });
});
