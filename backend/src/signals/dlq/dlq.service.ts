// ═══════════════════════════════════════════════════════════════
// src/signals/dlq/dlq.service.ts
//
// Servicio principal del Dead Letter Queue.
//
// GARANTÍAS:
//   - moveToDlq() es idempotente: llamarlo N veces con el mismo
//     evento solo incrementa retryCount, no crea duplicados.
//   - Usa transacciones Firestore para evitar race conditions.
//   - retryEvent() solo ejecuta si status !== 'retrying' (no double retry).
//   - Backoff exponencial: 30s → 60s → 120s.
//   - Ninguna operación lanza excepciones no controladas hacia arriba.
//
// ESTRUCTURA FIRESTORE:
//   signals/{signalId}/dlq/{eventId}
// ═══════════════════════════════════════════════════════════════

import {
  Injectable,
  Logger,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import * as admin from 'firebase-admin';
import {
  DlqRecord,
  DlqStatus,
  DlqConfig,
  DlqSummary,
  RetryResult,
  SerializedSignalEvent,
  DEFAULT_DLQ_CONFIG,
  calculateNextRetryDelay,
  nextStatusAfterFailure,
} from './dlq.types';
import { MetricsService } from '../../metrics/metrics.service';
import { FeatureFlagsService } from '../../config/feature-flags/feature-flags.service';

// Interfaz mínima de SignalEvent que DLQ necesita conocer.
// No importamos el tipo completo para mantener DLQ desacoplado
// del módulo de señales.
interface SignalEventInput {
  id: string;
  signalId: string;
  type: string;
  data: Record<string, unknown>;
  createdAt: Date | admin.firestore.Timestamp;
  createdBy: string;
  version: number;
}

// Callback que DlqService llama al hacer retry.
// El caller (EventStoreService) provee esta función.
export type RetryHandler = (
  signalId: string,
  event: SerializedSignalEvent,
) => Promise<void>;

@Injectable()
export class DlqService {
  private readonly logger = new Logger(DlqService.name);
  private readonly config: DlqConfig;
  private retryHandler?: RetryHandler;

    constructor(
      private readonly flags: FeatureFlagsService,
      config: Partial<DlqConfig> = {},
      private readonly metrics?: MetricsService,
    ) {
      this.config = { ...DEFAULT_DLQ_CONFIG, ...config };
    }

  // ── Registrar el handler de retry ────────────────────────────
  // EventStoreService llama a esto en su onModuleInit().
  // Evita circular dependency: DLQ no importa EventStore.
  registerRetryHandler(handler: RetryHandler): void {
    this.retryHandler = handler;
    this.logger.log('Retry handler registered');
  }

  // ── moveToDlq ─────────────────────────────────────────────────
  // Mueve un evento fallido al DLQ.
  // IDEMPOTENTE: si el evento ya está en DLQ, incrementa retryCount.
  // Usa transacción para evitar race conditions si dos workers
  // procesan el mismo evento simultáneamente.
  async moveToDlq(
    event: SignalEventInput,
    error: Error,
    context?: Record<string, unknown>,
  ): Promise<DlqRecord> {
    const db = admin.firestore();
    const dlqRef = this.dlqRef(db, event.signalId, event.id);

    const record = await db.runTransaction(async (tx) => {
      const existing = await tx.get(dlqRef);

      if (existing.exists) {
        // ── Evento ya en DLQ: incrementar retryCount ──────────
        const current = this.deserialize(existing.data()!);
        const newRetryCount = current.retryCount + 1;
        const newStatus = nextStatusAfterFailure(newRetryCount, this.config.maxRetries);
        const delayMs = calculateNextRetryDelay(newRetryCount, this.config);

        const updated: Partial<DlqRecord> = {
          retryCount: newRetryCount,
          status: newStatus,
          error: {
            message: error.message,
            stack: error.stack,
            code: (error as any).code,
            at: new Date(),
          },
          lastRetryAt: new Date(),
          nextRetryAt: new Date(Date.now() + delayMs),
        };

        tx.update(dlqRef, this.toFirestore(updated));

        this.logger.warn(
          `DLQ updated [${event.id}] retry=${newRetryCount} status=${newStatus}`,
          { signalId: event.signalId, error: error.message },
        );

        return { ...current, ...updated } as DlqRecord;
      }

      // ── Nuevo evento en DLQ ───────────────────────────────────
      const delayMs = calculateNextRetryDelay(0, this.config);
      const newRecord: DlqRecord = {
        id: event.id,
        signalId: event.signalId,
        originalEvent: this.serializeEvent(event),
        status: 'pending',
        retryCount: 0,
        maxRetries: this.config.maxRetries,
        error: {
          message: error.message,
          stack: error.stack,
          code: (error as any).code,
          at: new Date(),
        },
        nextRetryAt: new Date(Date.now() + delayMs),
        lastRetryAt: null,
        context,
      };

      tx.set(dlqRef, this.toFirestore(newRecord));

        this.logger.error(
          `DLQ new entry [${event.id}] type=${event.type}`,
          { signalId: event.signalId, error: error.message, context },
        );

        this.metrics?.recordDlqMove({
          type: event.type,
          error_code: (error as any).code ?? 'UNKNOWN',
        });

      return newRecord;
    });

    return record;
  }

  // ── retryEvent ────────────────────────────────────────────────
  // Reintenta procesar un evento desde DLQ.
  // Protecciones:
  //   - No reintenta si status === 'retrying' (doble retry)
  //   - No reintenta si status === 'exhausted' (sin retryHandler forzado)
  //   - No reintenta si nextRetryAt está en el futuro
  async retryEvent(
    signalId: string,
    eventId: string,
    force = false,
  ): Promise<RetryResult> {
    const db = admin.firestore();
    const dlqRef = this.dlqRef(db, signalId, eventId);

    const doc = await dlqRef.get();

    if (!doc.exists) {
      throw new NotFoundException(
        `DLQ record not found: signalId=${signalId} eventId=${eventId}`,
      );
    }

    const record = this.deserialize(doc.data()!);

    // Validaciones pre-retry
    if (record.status === 'resolved') {
      return {
        success: true,
        eventId,
        signalId,
        newStatus: 'resolved',
      };
    }

    if (record.status === 'retrying') {
      throw new ConflictException(
        `Event ${eventId} is already being retried`,
      );
    }

    if (record.status === 'exhausted' && !force) {
      return {
        success: false,
        eventId,
        signalId,
        error: `Max retries (${record.maxRetries}) exhausted. Use force=true to override.`,
        newStatus: 'exhausted',
      };
    }

    if (!force && record.nextRetryAt > new Date()) {
      const waitMs = record.nextRetryAt.getTime() - Date.now();
      return {
        success: false,
        eventId,
        signalId,
        error: `Retry not due yet. Wait ${Math.ceil(waitMs / 1000)}s or use force=true.`,
        newStatus: record.status,
      };
    }

    if (!this.retryHandler) {
      return {
        success: false,
        eventId,
        signalId,
        error: 'No retry handler registered',
        newStatus: record.status,
      };
    }

    // Marcar como 'retrying' antes de ejecutar
    await dlqRef.update(
      this.toFirestore({ status: 'retrying', lastRetryAt: new Date() }),
    );

    try {
      await this.retryHandler(signalId, record.originalEvent);

      // Éxito — marcar como resuelto
      await dlqRef.update(
        this.toFirestore({
          status: 'resolved',
          resolvedAt: new Date(),
          resolvedBy: 'system:auto-retry',
        }),
      );

      this.logger.log(`DLQ resolved [${eventId}]`, { signalId });

      this.metrics?.recordEvent({
        type: record.originalEvent.type,
        status: 'success',
        source: 'dlq_retry',
      });

      return { success: true, eventId, signalId, newStatus: 'resolved' };

    } catch (retryError) {
      // Fallo en el retry — actualizar con nuevo error y backoff
      const newRetryCount = record.retryCount + 1;
      const newStatus = nextStatusAfterFailure(newRetryCount, record.maxRetries);
      const delayMs = calculateNextRetryDelay(newRetryCount, this.config);

      await dlqRef.update(
        this.toFirestore({
          status: newStatus,
          retryCount: newRetryCount,
          error: {
            message: retryError.message,
            stack: retryError.stack,
            code: retryError.code,
            at: new Date(),
          },
          lastRetryAt: new Date(),
          nextRetryAt: new Date(Date.now() + delayMs),
        }),
      );

      this.logger.warn(
        `DLQ retry failed [${eventId}] attempt=${newRetryCount} status=${newStatus}`,
        { signalId, error: retryError.message },
      );

      this.metrics?.recordEvent({
        type: record.originalEvent.type,
        status: 'failed',
        source: 'dlq_retry',
      });

      return {
        success: false,
        eventId,
        signalId,
        error: retryError.message,
        newStatus,
      };
    }
  }

  // ── getRecord ─────────────────────────────────────────────────
  async getRecord(signalId: string, eventId: string): Promise<DlqRecord | null> {
    const db = admin.firestore();
    const doc = await this.dlqRef(db, signalId, eventId).get();
    return doc.exists ? this.deserialize(doc.data()!) : null;
  }

  // ── listBySignal ───────────────────────────────────────────────
  // Lista eventos en DLQ para una señal específica.
  async listBySignal(
    signalId: string,
    status?: DlqStatus,
    limit = 50,
  ): Promise<DlqRecord[]> {
    const db = admin.firestore();
    let query: admin.firestore.Query = db
      .collection('signals')
      .doc(signalId)
      .collection('dlq')
      .orderBy('error.at', 'desc')
      .limit(limit);

    if (status) {
      query = query.where('status', '==', status);
    }

    const snap = await query.get();
    return snap.docs.map((d) => this.deserialize(d.data()));
  }

  // ── getSummary ─────────────────────────────────────────────────
  // Resumen agregado para el admin panel.
  // Usa collectionGroup para ver DLQ de todas las señales.
  async getSummary(): Promise<DlqSummary> {
    const db = admin.firestore();
    const snap = await db.collectionGroup('dlq').get();

    const summary: DlqSummary = {
      total: snap.size,
      byStatus: { pending: 0, retrying: 0, resolved: 0, exhausted: 0 },
    };

    let oldestPendingAt: Date | undefined;

    snap.docs.forEach((doc) => {
      const data = doc.data();
      const status = data.status as DlqStatus;
      summary.byStatus[status] = (summary.byStatus[status] ?? 0) + 1;

      if (status === 'pending') {
        const errorAt = this.tsToDate(data.error?.at);
        if (errorAt && (!oldestPendingAt || errorAt < oldestPendingAt)) {
          oldestPendingAt = errorAt;
        }
      }
    });

    if (oldestPendingAt) summary.oldestPendingAt = oldestPendingAt;

    return summary;
  }

  // ── Serialización / Deserialización ───────────────────────────
  // Firestore guarda Timestamps — necesitamos convertir fechas
  // al escribir y Timestamps al leer.

  // Convierte un objeto parcial de DlqRecord a formato Firestore.
  // Nombre explícito del parámetro — nunca omitir.
  private toFirestore(data: Partial<DlqRecord>): Record<string, unknown> {
    const result: Record<string, unknown> = { ...data };

    // Convertir campos Date a Timestamp de Firestore
    if (data.nextRetryAt instanceof Date) {
      result.nextRetryAt = admin.firestore.Timestamp.fromDate(data.nextRetryAt);
    }
    if (data.lastRetryAt instanceof Date) {
      result.lastRetryAt = admin.firestore.Timestamp.fromDate(data.lastRetryAt);
    }
    if (data.resolvedAt instanceof Date) {
      result.resolvedAt = admin.firestore.Timestamp.fromDate(data.resolvedAt);
    }
    if (data.error?.at instanceof Date) {
      result.error = {
        ...data.error,
        at: admin.firestore.Timestamp.fromDate(data.error.at),
      };
    }

    return result;
  }

  // Convierte un documento Firestore a DlqRecord tipado.
  // Parámetro con nombre explícito: data.
  private deserialize(data: Record<string, unknown>): DlqRecord {
    return {
      id: data.id as string,
      signalId: data.signalId as string,
      originalEvent: data.originalEvent as SerializedSignalEvent,
      status: data.status as DlqStatus,
      retryCount: data.retryCount as number,
      maxRetries: data.maxRetries as number,
      error: {
        message: (data.error as any).message,
        stack: (data.error as any).stack,
        code: (data.error as any).code,
        at: this.tsToDate((data.error as any).at) ?? new Date(),
      },
      nextRetryAt: this.tsToDate(data.nextRetryAt as any) ?? new Date(),
      lastRetryAt: this.tsToDate(data.lastRetryAt as any) ?? null,
      resolvedAt: this.tsToDate(data.resolvedAt as any),
      resolvedBy: data.resolvedBy as string | undefined,
      context: data.context as Record<string, unknown> | undefined,
    };
  }

  // Convierte SignalEvent (con posible Timestamp de Firestore) a
  // SerializedSignalEvent (solo tipos primitivos, guardable en DLQ).
  private serializeEvent(event: SignalEventInput): SerializedSignalEvent {
    return {
      id: event.id,
      signalId: event.signalId,
      type: event.type,
      data: event.data,
      createdAt:
        event.createdAt instanceof Date
          ? event.createdAt.toISOString()
          : (event.createdAt as admin.firestore.Timestamp).toDate().toISOString(),
      createdBy: event.createdBy,
      version: event.version,
    };
  }

  // Convierte Timestamp de Firestore o Date a Date.
  // Retorna undefined si el valor es null/undefined.
  private tsToDate(
    value: admin.firestore.Timestamp | Date | null | undefined,
  ): Date | undefined {
    if (!value) return undefined;
    if (value instanceof Date) return value;
    if (typeof (value as any).toDate === 'function') {
      return (value as admin.firestore.Timestamp).toDate();
    }
    return undefined;
  }

  // Referencia al documento DLQ de un evento.
  // Path: signals/{signalId}/dlq/{eventId}
  private dlqRef(
    db: admin.firestore.Firestore,
    signalId: string,
    eventId: string,
  ): admin.firestore.DocumentReference {
    return db.collection('signals').doc(signalId).collection('dlq').doc(eventId);
  }
}
