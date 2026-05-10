// src/notifications/services/notification.service.ts
//
// Versión completa. Agrega enqueueOptionalEvent() que cierra el `any` hack
// en EventStoreService. Mantiene todos los métodos existentes.
// Reemplaza el archivo anterior.

import { Injectable, Logger } from '@nestjs/common';
import { InjectQueue } from '@nestjs/bullmq';
import { Queue } from 'bullmq';
import { NOTIFICATION_QUEUE } from '../notifications.module';
import { SignalEventType, OPTIONALLY_NOTIFIABLE_EVENTS } from '../../signals/events/event.types';
import { PriorityEngine } from '../engine/notification.engine';

// ─── Payloads de la queue ─────────────────────────────────────────────────────

export type NotificationJobType =
  | 'signal.created'
  | 'signal.tp_hit'
  | 'signal.sl_hit'
  | 'signal.cancelled'
  | 'signal.target_complete'
  | 'signal.optional_event'; // ← Nuevo tipo para eventos de edición

export interface SignalCreatedPayload {
  signalId: string;
  pair: string;
  direction: string;
  market: string;
  isVip: boolean;
  entryPrice: number;
}

export interface TpHitPayload {
  signalId: string;
  pair: string;
  tpIndex: number;
  tpPrice: number;
  profitPercent: number;
  isVip: boolean;
  market: string;
}

export interface SlHitPayload {
  signalId: string;
  pair: string;
  slPrice: number;
  lossPercent: number;
  isVip: boolean;
  market: string;
}

export interface OptionalEventPayload {
  signalId: string;
  eventType: SignalEventType; // El tipo original del evento
  [key: string]: any;        // El resto del payload del evento
}

export type NotificationPayload =
  | { type: 'signal.created'; data: SignalCreatedPayload }
  | { type: 'signal.tp_hit'; data: TpHitPayload }
  | { type: 'signal.sl_hit'; data: SlHitPayload }
  | { type: 'signal.cancelled'; data: { signalId: string; pair: string } }
  | { type: 'signal.target_complete'; data: TpHitPayload }
  | { type: 'signal.optional_event'; data: OptionalEventPayload };

// ─── Service ──────────────────────────────────────────────────────────────────

@Injectable()
export class NotificationService {
  private readonly logger = new Logger(NotificationService.name);
  private readonly priorityEngine = new PriorityEngine();

  constructor(
    @InjectQueue(NOTIFICATION_QUEUE)
    private readonly queue: Queue,
  ) {}

  // ── Métodos existentes (sin cambios) ──────────────────────────────────────

  async enqueueSignalCreated(data: SignalCreatedPayload): Promise<void> {
    await this._enqueue({ type: 'signal.created', data });
  }

  async enqueueTpHit(data: TpHitPayload): Promise<void> {
    await this._enqueue({ type: 'signal.tp_hit', data });
  }

  async enqueueSlHit(data: SlHitPayload): Promise<void> {
    await this._enqueue({ type: 'signal.sl_hit', data });
  }

  async enqueueTargetComplete(data: TpHitPayload): Promise<void> {
    await this._enqueue({ type: 'signal.target_complete', data });
  }

  async enqueueSignalCancelled(signalId: string, pair: string): Promise<void> {
    await this._enqueue({
      type: 'signal.cancelled',
      data: { signalId, pair },
    });
  }

  // ── NUEVO: Cierra el `any` hack en EventStoreService ──────────────────────
  //
  // Llamado desde EventStoreService.dispatchNotification() para los eventos
  // de edición total (SL_UPDATED, TP_PRICE_UPDATED, PARTIAL_CLOSE, etc.).
  // Solo se encola si el evento es OPTIONALLY_NOTIFIABLE y
  // payload.sendNotification === true (lo verifica el EventStore antes de llamar).

  async enqueueOptionalEvent(
    eventType: SignalEventType,
    payload: Record<string, any>,
  ): Promise<void> {
    if (!OPTIONALLY_NOTIFIABLE_EVENTS.has(eventType)) {
      this.logger.warn(
        `enqueueOptionalEvent called with non-optional event: ${eventType}`,
      );
      return;
    }

    await this._enqueue({
      type: 'signal.optional_event',
      data: {
        eventType,
        signalId: payload.signalId,
        ...payload,
      },
    });
  }

  // ── Stats de la queue (para admin panel) ──────────────────────────────────

  async getQueueStats() {
    const [waiting, active, completed, failed] = await Promise.all([
      this.queue.getWaitingCount(),
      this.queue.getActiveCount(),
      this.queue.getCompletedCount(),
      this.queue.getFailedCount(),
    ]);
    return { waiting, active, completed, failed };
  }

  // ── Privado ───────────────────────────────────────────────────────────────

  private async _enqueue(payload: NotificationPayload): Promise<void> {
    try {
      const priority = this._priorityFor(payload.type);
      const jobId = this._jobId(payload);

      const job = await this.queue.add(payload.type, payload, {
        jobId,
        priority,
        removeOnComplete: { count: 100 },
        removeOnFail: false,
      });

      this.logger.log(
        `Notification enqueued: ${payload.type} jobId=${job.id}`,
      );
    } catch (error) {
      // No propagamos — el EventStore no debe fallar por notificaciones
      this.logger.error(`Failed to enqueue notification: ${payload.type}`, error);
    }
  }

  private _priorityFor(type: NotificationJobType): number {
    const HIGH = 1;
    const NORMAL = 5;
    const LOW = 10;

    return {
      'signal.tp_hit': HIGH,
      'signal.sl_hit': HIGH,
      'signal.target_complete': HIGH,
      'signal.created': NORMAL,
      'signal.optional_event': NORMAL,
      'signal.cancelled': LOW,
    }[type] ?? NORMAL;
  }

  private _jobId(payload: NotificationPayload): string {
    const data = payload.data as any;
    const base = data.signalId ?? 'unknown';
    const suffix = payload.type === 'signal.tp_hit'
      ? `_tp${data.tpIndex}`
      : payload.type === 'signal.optional_event'
        ? `_${data.eventType}`
        : '';
    return `${payload.type}_${base}${suffix}_${Date.now()}`;
  }
}
