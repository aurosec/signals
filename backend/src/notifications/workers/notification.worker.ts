// src/notifications/workers/notification.worker.ts
//
// Worker completo — procesa todos los tipos de job incluyendo optional_event.
// Usa NotificationEngine (Builder + TargetResolver + AntiSpam + DeliveryManager).
// Reemplaza el archivo anterior.

import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Logger } from '@nestjs/common';
import { Job } from 'bullmq';

import { NOTIFICATION_QUEUE } from '../notifications.module';
import {
  NotificationPayload,
  OptionalEventPayload,
  SignalCreatedPayload,
  TpHitPayload,
  SlHitPayload,
} from '../services/notification.service';
import {
  NotificationBuilder,
  TargetResolver,
  AntiSpamGuard,
  DeliveryManager,
  NotificationEvent,
} from '../engine/notification.engine';
import { SignalEventType } from '../../signals/events/event.types';
import { TokenService } from '../services/token.service';

@Processor(NOTIFICATION_QUEUE, { concurrency: 5 })
export class NotificationWorker extends WorkerHost {
  private readonly logger = new Logger(NotificationWorker.name);

  constructor(
    private readonly builder: NotificationBuilder,
    private readonly resolver: TargetResolver,
    private readonly antiSpam: AntiSpamGuard,
    private readonly delivery: DeliveryManager,
    private readonly tokenService: TokenService,
  ) {
    super();
  }

  // ── Entry point ───────────────────────────────────────────────────────────

  async process(job: Job<NotificationPayload>): Promise<void> {
    this.logger.log(`Processing job ${job.id} type=${job.data.type}`);

    try {
      await this._dispatch(job.data);
      this.logger.log(`Job ${job.id} completed`);
    } catch (error) {
      this.logger.error(`Job ${job.id} failed (attempt ${job.attemptsMade + 1})`, error);
      throw error; // BullMQ aplica backoff y reintenta
    }
  }

  // ── Router de tipos ───────────────────────────────────────────────────────

  private async _dispatch(payload: NotificationPayload): Promise<void> {
    switch (payload.type) {
      case 'signal.created':
        return this._handleSignalCreated(payload.data);
      case 'signal.tp_hit':
        return this._handleTpHit(payload.data, SignalEventType.TP_HIT);
      case 'signal.target_complete':
        return this._handleTpHit(payload.data, SignalEventType.TARGET_COMPLETE);
      case 'signal.sl_hit':
        return this._handleSlHit(payload.data);
      case 'signal.cancelled':
        return this._handleCancelled(payload.data);
      case 'signal.optional_event':
        return this._handleOptionalEvent(payload.data);
      default:
        this.logger.warn(`Unknown job type, skipping: ${(payload as any).type}`);
    }
  }

  // ── Handlers por tipo ─────────────────────────────────────────────────────

  private async _handleSignalCreated(data: SignalCreatedPayload): Promise<void> {
    const event: NotificationEvent = {
      type: SignalEventType.SIGNAL_CREATED,
      signalId: data.signalId,
      payload: data,
    };

    const notification = this.builder.build(event);
    const target = await this.resolver.resolve({
      isVip: data.isVip,
      market: data.market,
      useTopics: true, // Broadcast a topics para nueva señal
    });

    await this.delivery.deliver(notification, target, data.signalId);
  }

  private async _handleTpHit(
    data: TpHitPayload,
    type: SignalEventType,
  ): Promise<void> {
    // Anti-spam: no repetir TP del mismo índice en <30s
    const spamKey = `${type}_tp${data.tpIndex}`;
    if (await this.antiSpam.shouldSkip(data.signalId, spamKey)) {
      this.logger.debug(`Anti-spam skip: ${spamKey}`);
      return;
    }

    const event: NotificationEvent = { type, signalId: data.signalId, payload: data };
    const notification = this.builder.build(event);

    // TPs: notificar a todos los suscritos al topic de TP alerts
    const target = { topic: 'tp_alerts', tokens: [] as string[] };
    await this.delivery.deliver(notification, target, data.signalId);
  }

  private async _handleSlHit(data: SlHitPayload): Promise<void> {
    const event: NotificationEvent = {
      type: SignalEventType.SL_HIT,
      signalId: data.signalId,
      payload: data,
    };

    const notification = this.builder.build(event);
    const target = { topic: 'tp_alerts', tokens: [] as string[] };
    await this.delivery.deliver(notification, target, data.signalId);
  }

  private async _handleCancelled(data: { signalId: string; pair: string }): Promise<void> {
    const event: NotificationEvent = {
      type: SignalEventType.SIGNAL_CANCELLED,
      signalId: data.signalId,
      payload: data,
    };

    const notification = this.builder.build(event);
    const target = { topic: 'signals_all', tokens: [] as string[] };
    await this.delivery.deliver(notification, target, data.signalId);
  }

  // ── Handler para eventos opcionales (edición total de señal) ──────────────

  private async _handleOptionalEvent(data: OptionalEventPayload): Promise<void> {
    const { eventType, signalId, ...rest } = data;

    // Anti-spam: ediciones frecuentes del mismo tipo no deben spammear
    if (await this.antiSpam.shouldSkip(signalId, eventType)) {
      this.logger.debug(`Anti-spam skip: ${eventType} for ${signalId}`);
      return;
    }

    const event: NotificationEvent = {
      type: eventType as SignalEventType,
      signalId,
      payload: { signalId, ...rest },
    };

    const notification = this.builder.build(event);

    // Eventos opcionales: notificar a quienes tienen esa señal
    // Usamos topic tp_alerts porque ya están suscritos a alertas de esa señal
    const target = { topic: 'tp_alerts', tokens: [] as string[] };
    await this.delivery.deliver(notification, target, signalId);
  }
}
