// src/notifications/engine/notification.engine.ts
//
// NotificationEngine completo: Builder + TargetResolver + PriorityEngine
// + AntiSpam + DeliveryManager + Tracking.
// Esta es la pieza central del sistema de notificaciones enterprise.

import { Injectable, Logger } from '@nestjs/common';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getMessaging, MulticastMessage } from 'firebase-admin/messaging';
import { SignalEventType } from '../../signals/events/event.types';
import { formatPrice, MarketDto } from '../../signals/events/dtos/event-payloads.dto';

// ─── Tipos internos del engine ────────────────────────────────────────────────

export type NotificationPriority = 'critical' | 'high' | 'normal' | 'low';

export interface NotificationPayload {
  title: string;
  body: string;
  sound: string;
  channelId: string;       // Android notification channel
  priority: NotificationPriority;
  collapseKey: string;     // Evita duplicados en dispositivo
  data: Record<string, string>; // Para deep linking en Flutter
  badge?: number;
}

export interface NotificationTarget {
  tokens: string[];
  topic?: string;          // Firebase topic alternativo para broadcast masivo
}

export interface NotificationEvent {
  type: SignalEventType;
  signalId: string;
  payload: Record<string, any>;
}

// ─── Notification Builder ─────────────────────────────────────────────────────

@Injectable()
export class NotificationBuilder {
  build(event: NotificationEvent): NotificationPayload {
    const { type, signalId, payload } = event;
    const market = payload.market as MarketDto ?? MarketDto.CRYPTO;

    switch (type) {

      // ── Siempre notifican ────────────────────────────────────

      case SignalEventType.SIGNAL_CREATED:
        return {
          title: `🚀 Nueva señal — ${payload.pair}`,
          body: `${this._direction(payload.direction)} en ${payload.pair} | Entrada: ${formatPrice(market, payload.entryPrice)}`,
          sound: 'new_signal',
          channelId: 'signals_channel',
          priority: 'high',
          collapseKey: `new_signal_${signalId}`,
          badge: 1,
          data: {
            type: 'SIGNAL_CREATED',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
            market: payload.market ?? '',
          },
        };

      case SignalEventType.TP_HIT: {
        const tpIdx = payload.tpIndex ?? payload.tpLevel?.replace('tp', '') ?? '?';
        const profit = payload.profitPercent ?? 0;
        return {
          title: `✅ TP${tpIdx} alcanzado — ${payload.pair}`,
          body: `+${Number(profit).toFixed(2)}% | ${formatPrice(market, payload.triggeredPrice ?? payload.tpPrice ?? 0)}`,
          sound: 'tp_hit',
          channelId: 'tp_channel',
          priority: 'critical',
          collapseKey: `tp_hit_${signalId}_${tpIdx}`,
          badge: 1,
          data: {
            type: 'TP_HIT',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            tpIndex: String(tpIdx),
            pair: payload.pair ?? '',
          },
        };
      }

      case SignalEventType.TARGET_COMPLETE:
        return {
          title: `🏆 ¡Objetivo completo! ${payload.pair}`,
          body: `Todos los TPs alcanzados | +${Number(payload.totalProfitPercent ?? 0).toFixed(2)}% total`,
          sound: 'target_complete',
          channelId: 'tp_channel',
          priority: 'critical',
          collapseKey: `target_${signalId}`,
          badge: 1,
          data: {
            type: 'TARGET_COMPLETE',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
          },
        };

      case SignalEventType.SL_HIT:
        return {
          title: `⚠️ Stop Loss ejecutado — ${payload.pair}`,
          body: `SL en ${formatPrice(market, payload.triggeredPrice ?? payload.slPrice ?? 0)} | Gestiona tu riesgo`,
          sound: 'sl_hit',
          channelId: 'sl_channel',
          priority: 'critical',
          collapseKey: `sl_hit_${signalId}`,
          badge: 1,
          data: {
            type: 'SL_HIT',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
          },
        };

      case SignalEventType.SIGNAL_CANCELLED:
        return {
          title: `❌ Señal cancelada — ${payload.pair ?? ''}`,
          body: `La señal de ${payload.pair ?? ''} fue cancelada por el equipo`,
          sound: 'default',
          channelId: 'signals_channel',
          priority: 'normal',
          collapseKey: `cancelled_${signalId}`,
          data: {
            type: 'SIGNAL_CANCELLED',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
          },
        };

      // ── Opcionales (solo si admin activó sendNotification) ────

      case SignalEventType.SL_MOVED_TO_BE:
        return {
          title: `⚡ SL a Break Even — ${payload.pair}`,
          body: `Tu posición en ${payload.pair} está protegida. SL movido a entrada.`,
          sound: 'update',
          channelId: 'updates_channel',
          priority: 'high',
          collapseKey: `sl_be_${signalId}`,
          data: {
            type: 'SL_MOVED_TO_BE',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
            newSl: String(payload.newSl ?? ''),
          },
        };

      case SignalEventType.SL_UPDATED:
        return {
          title: `🔄 Stop Loss actualizado — ${payload.pair}`,
          body: `SL: ${formatPrice(market, payload.previousSl ?? 0)} → ${formatPrice(market, payload.newSl ?? 0)}`,
          sound: 'update',
          channelId: 'updates_channel',
          priority: 'high',
          collapseKey: `sl_update_${signalId}`,
          data: {
            type: 'SL_UPDATED',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
            newSl: String(payload.newSl ?? ''),
          },
        };

      case SignalEventType.TP_PRICE_UPDATED:
        return {
          title: `📈 TP${payload.tpIndex} actualizado — ${payload.pair}`,
          body: `Nuevo objetivo: ${formatPrice(market, payload.newPrice ?? 0)} (+${Number(payload.newPercentage ?? 0).toFixed(2)}%)`,
          sound: 'update',
          channelId: 'updates_channel',
          priority: 'normal',
          collapseKey: `tp_update_${signalId}_${payload.tpIndex}`,
          data: {
            type: 'TP_PRICE_UPDATED',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            tpIndex: String(payload.tpIndex ?? ''),
            pair: payload.pair ?? '',
          },
        };

      case SignalEventType.TP_ADDED:
        return {
          title: `🎯 Nuevo TP${payload.tpIndex} añadido — ${payload.pair}`,
          body: `Objetivo adicional: ${formatPrice(market, payload.price ?? 0)} (+${Number(payload.percentage ?? 0).toFixed(2)}%)`,
          sound: 'tp_hit',
          channelId: 'updates_channel',
          priority: 'normal',
          collapseKey: `tp_added_${signalId}_${payload.tpIndex}`,
          data: {
            type: 'TP_ADDED',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
          },
        };

      case SignalEventType.PARTIAL_CLOSE:
        return {
          title: `💰 Cierre parcial ${payload.percentage}% — ${payload.pair}`,
          body: `+${Number(payload.profitPercent ?? 0).toFixed(2)}% asegurado | Posición parcialmente cerrada`,
          sound: 'tp_hit',
          channelId: 'tp_channel',
          priority: 'high',
          collapseKey: `partial_close_${signalId}`,
          data: {
            type: 'PARTIAL_CLOSE',
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
            pair: payload.pair ?? '',
            percentage: String(payload.percentage ?? ''),
          },
        };

      default:
        return {
          title: `📊 Actualización — ${payload.pair ?? 'Señal'}`,
          body: 'Estado de la señal actualizado',
          sound: 'default',
          channelId: 'signals_channel',
          priority: 'low',
          collapseKey: `update_${signalId}`,
          data: {
            type: String(type),
            signalId,
            screen: 'signal_detail',
            action: 'OPEN_SIGNAL',
          },
        };
    }
  }

  private _direction(dir: string): string {
    return ['buy', 'long'].includes(dir?.toLowerCase()) ? '🟢 COMPRA' : '🔴 VENTA';
  }
}

// ─── Priority Engine ──────────────────────────────────────────────────────────

@Injectable()
export class PriorityEngine {
  getAndroidPriority(priority: NotificationPriority): 'high' | 'normal' {
    return priority === 'critical' || priority === 'high' ? 'high' : 'normal';
  }

  getApnsPriority(priority: NotificationPriority): string {
    return priority === 'critical' || priority === 'high' ? '10' : '5';
  }

  getBullMQPriority(priority: NotificationPriority): number {
    // BullMQ: menor número = mayor prioridad
    return { critical: 1, high: 2, normal: 5, low: 10 }[priority] ?? 5;
  }
}

// ─── Target Resolver ──────────────────────────────────────────────────────────

@Injectable()
export class TargetResolver {
  private readonly db = getFirestore();
  private readonly logger = new Logger(TargetResolver.name);

  /**
   * Resuelve a quiénes enviar la notificación según las reglas de segmentación.
   * Segmentos:
   *   - VIP: solo usuarios con subscriptionTier = 'vip'
   *   - Free: todos los usuarios con token FCM
   *   - Por mercado: usuarios con preferencia activa para ese mercado
   *   - Usuarios con señal abierta: si ya están en la señal → skip (anti-redundancia)
   */
  async resolve(params: {
    isVip: boolean;
    market?: string;
    signalId?: string;
    useTopics?: boolean; // true = usar Firebase Topics en lugar de tokens
  }): Promise<NotificationTarget> {
    if (params.useTopics) {
      return this._resolveViaTopics(params.isVip, params.market);
    }
    return this._resolveViaTokens(params.isVip, params.market);
  }

  private _resolveViaTopics(isVip: boolean, market?: string): NotificationTarget {
    // Firebase Topics: el admin panel ya suscribió cada usuario al topic correcto
    // al hacer login (TopicService en fcm_phase6).
    // Esta estrategia es O(1) — no necesita leer Firestore.
    const topics: string[] = [];

    if (isVip) {
      topics.push('signals_vip');
    } else {
      topics.push(market ? `market_${market}` : 'signals_all');
    }

    // Para señales libres también notificamos a todos los del mercado
    if (!isVip && market) {
      topics.push('signals_all');
    }

    // Usar el primer topic (las notificaciones a múltiples topics
    // se hacen en el worker haciendo múltiples calls)
    return { topic: topics[0], tokens: [] };
  }

  private async _resolveViaTokens(isVip: boolean, market?: string): Promise<NotificationTarget> {
    // Resolución individual — útil para segmentación avanzada
    let query: FirebaseFirestore.Query = this.db
      .collection('users')
      .where('fcmToken', '!=', null);

    if (isVip) {
      query = query.where('subscriptionTier', '==', 'vip');
    }

    if (market) {
      query = query.where(
        `notificationPreferences.markets.${market}`, '==', true
      );
    }

    const snap = await query.get();
    const tokens = snap.docs
      .map((d) => d.data().fcmToken as string)
      .filter(Boolean);

    this.logger.debug(`Resolved ${tokens.length} target tokens`);
    return { tokens };
  }
}

// ─── Anti-Spam Guard ──────────────────────────────────────────────────────────

@Injectable()
export class AntiSpamGuard {
  private readonly db = getFirestore();
  private readonly COOLDOWN_MS = 30_000; // 30 segundos entre notificaciones del mismo evento

  /**
   * Retorna true si se debe SKIP la notificación (cooldown activo).
   * Usa Firestore para cooldown persistente entre instancias/pods.
   */
  async shouldSkip(signalId: string, eventType: string): Promise<boolean> {
    const key = `cooldown_${signalId}_${eventType}`;
    const ref = this.db.collection('_notification_cooldown').doc(key);
    const doc = await ref.get();

    if (!doc.exists) {
      await ref.set({ at: Timestamp.now() });
      return false;
    }

    const lastAt = (doc.data()!.at as Timestamp).toDate();
    const elapsed = Date.now() - lastAt.getTime();

    if (elapsed < this.COOLDOWN_MS) {
      return true; // Skip — cooldown activo
    }

    await ref.update({ at: Timestamp.now() });
    return false;
  }
}

// ─── Delivery Manager ─────────────────────────────────────────────────────────

@Injectable()
export class DeliveryManager {
  private readonly messaging = getMessaging();
  private readonly db = getFirestore();
  private readonly logger = new Logger(DeliveryManager.name);

  private readonly priorityEngine = new PriorityEngine();
  private readonly CHUNK_SIZE = 500; // Límite de FCM por multicast

  /**
   * Entrega la notificación al destino especificado.
   * Soporta: topic broadcast y token multicast.
   * Limpia tokens inválidos automáticamente.
   * Registra tracking de entrega en Firestore.
   */
  async deliver(
    notification: NotificationPayload,
    target: NotificationTarget,
    signalId: string,
  ): Promise<void> {
    if (target.topic) {
      await this._sendToTopic(notification, target.topic, signalId);
    } else if (target.tokens.length > 0) {
      await this._sendMulticast(notification, target.tokens, signalId);
    }
  }

  private async _sendToTopic(
    n: NotificationPayload,
    topic: string,
    signalId: string,
  ): Promise<void> {
    const message = this._buildTopicMessage(n, topic);
    const messageId = await this.messaging.send(message);

    this.logger.log(`FCM topic sent: topic=${topic} messageId=${messageId}`);
    await this._trackSent(signalId, n.data.type, 'topic', topic);
  }

  private async _sendMulticast(
    n: NotificationPayload,
    tokens: string[],
    signalId: string,
  ): Promise<void> {
    let totalSuccess = 0;
    let totalFailed = 0;

    // Batches de 500 — límite de FCM
    for (let i = 0; i < tokens.length; i += this.CHUNK_SIZE) {
      const chunk = tokens.slice(i, i + this.CHUNK_SIZE);
      const message = this._buildMulticastMessage(n, chunk);
      const response = await this.messaging.sendEachForMulticast(message);

      totalSuccess += response.successCount;
      totalFailed += response.failureCount;

      // Limpiar tokens inválidos
      await this._cleanInvalidTokens(tokens, response.responses);
    }

    this.logger.log(
      `FCM multicast: ${totalSuccess} ok, ${totalFailed} failed | signalId=${signalId}`
    );
    await this._trackSent(signalId, n.data.type, 'multicast', undefined, totalSuccess);
  }

  private _buildTopicMessage(n: NotificationPayload, topic: string) {
    return {
      topic,
      notification: { title: n.title, body: n.body },
      data: { ...n.data, sentAt: Date.now().toString() },
      android: {
        priority: this.priorityEngine.getAndroidPriority(n.priority) as any,
        notification: {
          sound: n.sound === 'default' ? undefined : `${n.sound}.wav`,
          channelId: n.channelId,
          notificationCount: n.badge ?? 1,
        },
        collapseKey: n.collapseKey,
      },
      apns: {
        payload: {
          aps: {
            sound: n.sound === 'default' ? 'default' : `${n.sound}.wav`,
            badge: n.badge ?? 1,
            contentAvailable: true,
          },
        },
        headers: {
          'apns-priority': this.priorityEngine.getApnsPriority(n.priority),
          'apns-push-type': 'alert',
          'apns-collapse-id': n.collapseKey,
        },
      },
    };
  }

  private _buildMulticastMessage(n: NotificationPayload, tokens: string[]): MulticastMessage {
    return {
      tokens,
      notification: { title: n.title, body: n.body },
      data: { ...n.data, sentAt: Date.now().toString() },
      android: {
        priority: this.priorityEngine.getAndroidPriority(n.priority) as any,
        notification: {
          sound: n.sound === 'default' ? undefined : `${n.sound}.wav`,
          channelId: n.channelId,
          notificationCount: n.badge ?? 1,
        },
        collapseKey: n.collapseKey,
      },
      apns: {
        payload: {
          aps: {
            sound: n.sound === 'default' ? 'default' : `${n.sound}.wav`,
            badge: n.badge ?? 1,
          },
        },
        headers: {
          'apns-priority': this.priorityEngine.getApnsPriority(n.priority),
          'apns-collapse-id': n.collapseKey,
        },
      },
    };
  }

  // ── Limpieza de tokens inválidos ────────────────────────────────────────────

  private async _cleanInvalidTokens(
    tokens: string[],
    responses: Array<{ success: boolean; error?: any }>,
  ): Promise<void> {
    const INVALID_CODES = [
      'messaging/registration-token-not-registered',
      'messaging/invalid-registration-token',
      'messaging/invalid-argument',
    ];

    const invalidTokens = tokens.filter(
      (_, i) =>
        !responses[i].success &&
        INVALID_CODES.includes(responses[i].error?.code ?? '')
    );

    if (invalidTokens.length === 0) return;

    this.logger.warn(`Removing ${invalidTokens.length} invalid FCM tokens`);

    // Buscar y desactivar en Firestore
    for (const token of invalidTokens) {
      const snap = await this.db
        .collectionGroup('fcm_tokens')
        .where('token', '==', token)
        .get();

      for (const doc of snap.docs) {
        await doc.ref.update({ isActive: false });
      }
    }
  }

  // ── Tracking de entregas ────────────────────────────────────────────────────

  private async _trackSent(
    signalId: string,
    eventType: string,
    method: 'topic' | 'multicast',
    topic?: string,
    successCount?: number,
  ): Promise<void> {
    try {
      await this.db.collection('notification_events').add({
        type: 'NOTIFICATION_SENT',
        signalId,
        eventType,
        method,
        topic: topic ?? null,
        successCount: successCount ?? null,
        sentAt: Timestamp.now(),
      });
    } catch {
      // El tracking no debe romper el flujo principal
    }
  }
}
