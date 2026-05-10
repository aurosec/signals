import {
  Injectable,
  Logger,
  BadRequestException,
  InternalServerErrorException,
  ConflictException,
  OnModuleInit,
} from '@nestjs/common';
import { Firestore, FieldValue, Timestamp, Transaction } from '@google-cloud/firestore';
import { ulid } from 'ulid';
import { Optional } from '@nestjs/common';
import { NotificationService } from '../../notifications/services/notification.service';
import {
  SignalEvent,
  SignalEventType,
  SignalProjection,
  OPTIONALLY_NOTIFIABLE_EVENTS,
  ALWAYS_NOTIFIABLE_EVENTS,
} from './event.types';
import { EventValidatorService } from './event-validator.service';
import { SignalProjectionService } from '../projections/signal-projection.service';
import { DlqService } from '../dlq/dlq.service';
import { SnapshotService } from '../projections/snapshot.service';
import { SerializableProjection } from '../projections/snapshot.types';
import { MetricsService } from '../../metrics/metrics.service';
import { FeatureFlagsService } from '../../config/feature-flags/feature-flags.service';

@Injectable()
export class EventStoreService implements OnModuleInit {
  private readonly logger = new Logger(EventStoreService.name);
  private readonly EVENTS_COLLECTION = 'events';
  private readonly SIGNALS_COLLECTION = 'signals';

  constructor(
    private readonly firestore: Firestore,
    private readonly validator: EventValidatorService,
    private readonly projection: SignalProjectionService,
    private readonly dlq: DlqService,
    private readonly snapshots: SnapshotService,
    private readonly metrics: MetricsService,
    private readonly flags: FeatureFlagsService,
    @Optional()
    private readonly notificationService: NotificationService,
  ) {}

  onModuleInit() {
    this.dlq.registerRetryHandler(async (signalId, event) => {
      this.logger.log(`DLQ Retry triggered: ${event.id} for signal ${signalId}`);
      
      // Convertir SerializedSignalEvent a SignalEvent (Firestore compatible)
      const firestoreEvent: SignalEvent = {
        ...event,
        createdAt: Timestamp.fromDate(new Date(event.createdAt)),
        processed: false,
      } as any;

      // Re-proyectar desde este evento
      await this.replayProjection(signalId);
    });
  }

  async append(
    dto: Omit<SignalEvent, 'id' | 'createdAt' | 'processed' | 'version'>,
    expectedVersion?: number,
  ): Promise<SignalEvent> {
    this.logger.log(`Appending event: ${dto.type} for signal ${dto.signalId}`);

    this.validator.validate(dto.type, dto.data);

    const eventId = ulid();

    try {
      // ── Fase 3: Invalida snapshot stale ──
      // Solo si el flag está activo.
      if (this.flags.isEnabled('ENABLE_PROJECTION_SNAPSHOTS')) {
        this.snapshots.invalidate(dto.signalId)
          .catch(err => this.logger.warn(`Failed to invalidate snapshot for ${dto.signalId}: ${err.message}`));
      }

      return await this.firestore.runTransaction(async (tx) => {
        const lastEvent = await this.getLastEvent(tx, dto.signalId);
        const currentVersion = lastEvent?.version ?? 0;

        if (expectedVersion !== undefined && currentVersion !== expectedVersion) {
          throw new ConflictException(
            `Optimistic locking failed: signal ${dto.signalId} is at version ${currentVersion}, but you provided ${expectedVersion}. Please reload.`
          );
        }

        const nextVersion = currentVersion + 1;

        const event: SignalEvent = {
          ...dto,
          id: eventId,
          createdAt: Timestamp.now(),
          processed: false,
          version: nextVersion,
        };

        const eventRef = this.eventsCol(dto.signalId).doc(eventId);
        tx.set(eventRef, event);

        const signalRef = this.signalsCol().doc(dto.signalId);
        tx.update(signalRef, {
          eventCount: FieldValue.increment(1),
          lastEventType: dto.type,
          updatedAt: FieldValue.serverTimestamp(),
        });

        // Proyección asíncrona
        setImmediate(() => {
          this.replayProjection(dto.signalId).then(() => {
            this.metrics.recordEvent({
              type: dto.type,
              status: 'success',
              source: 'automation', // Adjust based on actual context if possible
            });
          }).catch((err) => {
            this.logger.error(`Projection failed for ${dto.signalId}`, err);
          });

          // ← NUEVO: Disparar notificación de forma asíncrona
          const isAlways = ALWAYS_NOTIFIABLE_EVENTS.has(dto.type as SignalEventType);
          const isOptional = OPTIONALLY_NOTIFIABLE_EVENTS.has(dto.type as SignalEventType);
          
          if ((isAlways || isOptional) && this.notificationService) {
            if (isOptional && dto.data.sendNotification !== true) {
               // Do not dispatch
            } else {
              this.dispatchNotification(dto.type as SignalEventType, dto.signalId, dto.data)
                .catch(err => this.logger.error(`Notification dispatch failed for ${dto.signalId}`, err));
            }
          }
        });

        return event;
      });
    } catch (error) {
      this.logger.error(`Failed to append event ${dto.type}`, error);
      if (error.code === 10) {
        throw new ConflictException('Concurrent modification, please retry');
      }
      throw new InternalServerErrorException('Event store write failed');
    }
  }

  async replayProjection(
    signalId: string,
  ): Promise<SignalProjection> {
    this.logger.log(`Replaying projection for signal ${signalId}`);

    const stopTimer = this.metrics.startProjectionTimer({
      signal_id: signalId,
    });

    try {
      // ── Fase 3: Snapshot ───────────────
      // Consultar todos los eventos (necesario para el contexto de replay)
      const allEvents = await this.getEvents(signalId, undefined, 1000);
      
      if (allEvents.length === 0) {
        throw new BadRequestException(`No events found for signal ${signalId}`);
      }

      // Buscar snapshot y determinar desde dónde empezar
      const useSnapshots = this.flags.isEnabled('ENABLE_PROJECTION_SNAPSHOTS');
      
      let baseState = {};
      let fromVersion = 0;
      
      if (useSnapshots) {
        const context = await this.snapshots.buildReplayContext(signalId, allEvents);
        baseState = context.baseState;
        fromVersion = context.fromVersion;
      }

      const eventsToApply = allEvents.filter(e => e.version > fromVersion);

      // Ejecutar el reduce desde el estado base
      const projection = eventsToApply.reduce((acc, event) => {
        return this.projection.applyEvent(acc, event);
      }, baseState as SignalProjection);

      // ── Fase 3: Guardar Snapshot ───────
      // Si el número de eventos es múltiplo del intervalo, guardar nuevo snapshot
      if (useSnapshots && this.snapshots.shouldCreateSnapshot(allEvents.length)) {
        this.snapshots.save(
          signalId, 
          projection as unknown as SerializableProjection, 
          allEvents[allEvents.length - 1].version
        ).catch(err => this.logger.warn(`Failed to save snapshot for ${signalId}: ${err.message}`));
      }

      // Actualizar Firestore con la proyección final
      await this.signalsCol().doc(signalId).update({
        ...projection,
        updatedAt: FieldValue.serverTimestamp(),
      });

      stopTimer();
      return projection;

    } catch (error) {
      this.logger.error(`Projection failed for ${signalId}`, error);
      
      // ── Fase 2: Dead Letter Queue ──────
      // Si falla la proyección, intentamos mover el último evento al DLQ
      const lastEvents = await this.getEvents(signalId, undefined, 1);
      if (lastEvents.length > 0) {
        await this.dlq.moveToDlq(lastEvents[0], error, { stage: 'replay_projection' });
      }

      stopTimer();
      throw error;
    }
  }

  async getEvents(
    signalId: string,
    startAfterId?: string,
    limit = 50,
  ): Promise<SignalEvent[]> {
    let query = this.eventsCol(signalId)
      .orderBy('createdAt', 'asc')
      .limit(limit);

    if (startAfterId) {
      const cursor = await this.eventsCol(signalId).doc(startAfterId).get();
      if (cursor.exists) query = query.startAfter(cursor);
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => doc.data() as SignalEvent);
  }

  private eventsCol(signalId: string) {
    return this.signalsCol().doc(signalId).collection(this.EVENTS_COLLECTION);
  }

  private signalsCol() {
    return this.firestore.collection(this.SIGNALS_COLLECTION);
  }

  private async getLastEvent(
    tx: Transaction,
    signalId: string,
  ): Promise<SignalEvent | null> {
    const snapshot = await tx.get(
      this.eventsCol(signalId)
        .orderBy('createdAt', 'desc')
        .limit(1)
    );

    return !snapshot.empty ? (snapshot.docs[0].data() as SignalEvent) : null;
  }

  private async dispatchNotification(
    eventType: SignalEventType,
    signalId: string,
    payload: Record<string, any>,
  ): Promise<void> {
    try {
      const isAlways = ALWAYS_NOTIFIABLE_EVENTS.has(eventType);
      const isOptional = OPTIONALLY_NOTIFIABLE_EVENTS.has(eventType);

      if (!isAlways && !isOptional) return;
      if (isOptional && payload.sendNotification !== true) return;

      switch (eventType) {
        case SignalEventType.SIGNAL_CREATED:
          await this.notificationService.enqueueSignalCreated({
            signalId,
            pair: payload.pair,
            direction: payload.direction,
            market: payload.market,
            isVip: payload.isVip ?? false,
            entryPrice: payload.entryPrice,
          });
          break;

        case SignalEventType.TP_HIT:
          await this.notificationService.enqueueTpHit({
            signalId,
            pair: payload.pair,
            tpIndex: payload.tpIndex,
            tpPrice: payload.tpPrice,
            profitPercent: payload.profitPercent,
            isVip: payload.isVip ?? false,
            market: payload.market,
          });
          break;

        case SignalEventType.SL_HIT:
          await this.notificationService.enqueueSlHit({
            signalId,
            pair: payload.pair,
            slPrice: payload.slPrice,
            lossPercent: payload.lossPercent,
            isVip: payload.isVip ?? false,
            market: payload.market,
          });
          break;

        case SignalEventType.SIGNAL_CANCELLED:
          await this.notificationService.enqueueSignalCancelled(
            signalId,
            payload.pair,
          );
          break;
        
        // Eventos opcionales (SL_UPDATED, TP_PRICE_UPDATED, etc.)
        default:
          if (isOptional) {
            await this.notificationService.enqueueOptionalEvent(eventType, {
              ...payload,
              signalId,
            });
          }
          break;
      }
    } catch (error) {
      this.logger.error(
        `Notification dispatch failed for event=${eventType} signalId=${signalId}`,
        error,
      );
    }
  }
}
