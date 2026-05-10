// src/market/services/market-alert.scheduler.ts
//
// Cron que ejecuta ContextEngine.analyze() cada 15 minutos.
// Para cada alerta CRITICAL o HIGH, envía una notificación push
// al topic correspondiente vía el DeliveryManager existente.
//
// Flujo:
//   1. EventFeedService.getUpcomingEvents(30) → eventos en próximos 30 min
//   2. ContextEngine.analyze(events) → alertas contextuales
//   3. Para alertas CRITICAL/HIGH → FCM topic 'economic_events_high'
//   4. Para TODAS las alertas ≥ MEDIUM → FCM topic 'economic_events'
//
// Anti-spam: usa Firestore cooldown para no repetir la misma alerta
// del mismo evento + señal en menos de 30 minutos.

import { Injectable, Logger, Inject } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';

import { EventFeedService } from './event-feed.service';
import { ContextEngine } from './context.engine';
import { ContextualAlert, RiskLevel } from '../types/market.types';

@Injectable()
export class MarketAlertScheduler {
  private readonly logger = new Logger(MarketAlertScheduler.name);
  private readonly db = getFirestore();
  private readonly messaging = getMessaging();

  // Cooldown: no repetir misma alerta (mismo evento + misma señal) en 30 min
  private readonly COOLDOWN_MS = 30 * 60 * 1000;

  constructor(
    private readonly eventFeed: EventFeedService,
    private readonly contextEngine: ContextEngine,
  ) {}

  // ── Cron: cada 15 minutos ─────────────────────────────────────────────────
  @Cron('0 */15 * * * *')
  async dispatchContextAlerts(): Promise<void> {
    this.logger.log('Running context alert dispatch...');

    try {
      // 1. Obtener eventos próximos en 30 minutos
      const events = await this.eventFeed.getUpcomingEvents(30);
      if (events.length === 0) {
        this.logger.debug('No upcoming events in next 30 min, skipping');
        return;
      }

      this.logger.log(`Found ${events.length} upcoming events, analyzing...`);

      // 2. Generar alertas contextuales
      const alerts = await this.contextEngine.analyze(events);
      if (alerts.length === 0) {
        this.logger.debug('No alerts generated (no active signals affected)');
        return;
      }

      this.logger.log(`Generated ${alerts.length} context alerts`);

      // 3. Despachar notificaciones
      let sentHigh = 0;
      let sentAll = 0;
      let skipped = 0;

      for (const alert of alerts) {
        // Anti-spam: verificar cooldown
        const cooldownKey = `${alert.eventId}_${alert.signal.signalId}`;
        if (await this._isInCooldown(cooldownKey)) {
          skipped++;
          continue;
        }

        // Solo CRITICAL y HIGH van al topic de alto impacto
        if (alert.riskLevel === RiskLevel.CRITICAL || alert.riskLevel === RiskLevel.HIGH) {
          await this._sendToTopic('economic_events_high', alert);
          sentHigh++;
        }

        // Todas las alertas MEDIUM+ van al topic general
        if (this._riskOrder(alert.riskLevel) >= this._riskOrder(RiskLevel.MEDIUM)) {
          await this._sendToTopic('economic_events', alert);
          sentAll++;
        }

        // Registrar cooldown
        await this._setCooldown(cooldownKey);
      }

      this.logger.log(
        `Context alerts dispatched: ${sentHigh} high-impact, ${sentAll} general, ${skipped} skipped (cooldown)`,
      );
    } catch (error) {
      this.logger.error(`Context alert dispatch failed: ${error.message}`, error.stack);
    }
  }

  // ── Envío a topic FCM ─────────────────────────────────────────────────────

  private async _sendToTopic(topic: string, alert: ContextualAlert): Promise<void> {
    try {
      const message = {
        topic,
        notification: {
          title: alert.headline,
          body: alert.recommendation,
        },
        data: {
          type: 'CONTEXT_ALERT',
          eventId: alert.eventId,
          signalId: alert.signal.signalId,
          riskLevel: alert.riskLevel,
          pair: alert.signal.pair,
          screen: 'signal_detail',
          action: 'OPEN_SIGNAL',
          detail: alert.detail,
          sentAt: Date.now().toString(),
        },
        android: {
          priority: 'high' as const,
          notification: {
            sound: alert.riskLevel === RiskLevel.CRITICAL ? 'alert_critical' : 'update',
            channelId: 'economic_events_channel',
          },
          collapseKey: `context_${alert.eventId}`,
        },
        apns: {
          payload: {
            aps: {
              sound: alert.riskLevel === RiskLevel.CRITICAL ? 'alert_critical.wav' : 'update.wav',
              badge: 1,
              contentAvailable: true,
            },
          },
          headers: {
            'apns-priority': '10',
            'apns-collapse-id': `context_${alert.eventId}`,
          },
        },
      };

      const messageId = await this.messaging.send(message);
      this.logger.debug(`FCM sent to ${topic}: ${messageId}`);
    } catch (error) {
      this.logger.warn(`FCM send to ${topic} failed: ${error.message}`);
    }
  }

  // ── Anti-spam cooldown ────────────────────────────────────────────────────

  private async _isInCooldown(key: string): Promise<boolean> {
    try {
      const ref = this.db.collection('_market_alert_cooldown').doc(key);
      const doc = await ref.get();

      if (!doc.exists) return false;

      const lastAt = (doc.data()!.at as Timestamp).toDate();
      return (Date.now() - lastAt.getTime()) < this.COOLDOWN_MS;
    } catch {
      return false; // En caso de error, dejar pasar
    }
  }

  private async _setCooldown(key: string): Promise<void> {
    try {
      await this.db
        .collection('_market_alert_cooldown')
        .doc(key)
        .set({ at: Timestamp.now() });
    } catch {
      // Cooldown no debe romper el flujo
    }
  }

  private _riskOrder(risk: RiskLevel): number {
    return { critical: 5, high: 4, medium: 3, low: 2, neutral: 1 }[risk] ?? 0;
  }
}
