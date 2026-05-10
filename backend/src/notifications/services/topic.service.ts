// src/notifications/services/topic.service.ts

import { Injectable, Logger } from '@nestjs/common';
import { getMessaging } from 'firebase-admin/messaging';

export type NotificationTopic =
  | 'signals_all'
  | 'signals_vip'
  | 'market_crypto'
  | 'market_forex'
  | 'market_stocks'
  | 'market_commodities'
  | 'tp_alerts'
  | 'economic_events'
  | 'economic_events_high';

export interface TopicPreferences {
  markets: {
    crypto: boolean;
    forex: boolean;
    stocks: boolean;
    commodities: boolean;
  };
  tpAlerts: boolean;
  economicEvents?: boolean;
  highImpactOnly?: boolean;
}

@Injectable()
export class TopicService {
  private readonly logger = new Logger(TopicService.name);
  private readonly messaging = getMessaging();

  // ── Suscribir token a topics según preferencias ───────────────────────────

  async applyPreferences(
    token: string,
    preferences: TopicPreferences,
    isVip: boolean,
  ): Promise<void> {
    const toSubscribe: NotificationTopic[] = ['signals_all'];
    const toUnsubscribe: NotificationTopic[] = [];

    // VIP topic
    if (isVip) {
      toSubscribe.push('signals_vip');
    } else {
      toUnsubscribe.push('signals_vip');
    }

    // Market topics
    const markets: Array<{
      key: keyof TopicPreferences['markets'];
      topic: NotificationTopic;
    }> = [
      { key: 'crypto', topic: 'market_crypto' },
      { key: 'forex', topic: 'market_forex' },
      { key: 'stocks', topic: 'market_stocks' },
      { key: 'commodities', topic: 'market_commodities' },
    ];

    for (const { key, topic } of markets) {
      if (preferences.markets[key]) {
        toSubscribe.push(topic);
      } else {
        toUnsubscribe.push(topic);
      }
    }

    // TP alerts topic
    if (preferences.tpAlerts) {
      toSubscribe.push('tp_alerts');
    } else {
      toUnsubscribe.push('tp_alerts');
    }

    // Economic events topics
    if (preferences.economicEvents) {
      if (preferences.highImpactOnly) {
        toSubscribe.push('economic_events_high');
        toUnsubscribe.push('economic_events');
      } else {
        toSubscribe.push('economic_events');
        toUnsubscribe.push('economic_events_high');
      }
    } else {
      toUnsubscribe.push('economic_events', 'economic_events_high');
    }

    // Ejecutar en paralelo
    await Promise.allSettled([
      this.subscribeToTopics(token, toSubscribe),
      this.unsubscribeFromTopics(token, toUnsubscribe),
    ]);
  }

  // ── Suscripción inicial al hacer login/register ───────────────────────────

  async subscribeOnLogin(
    token: string,
    isVip: boolean,
    market: string = 'crypto',
  ): Promise<void> {
    const topics: NotificationTopic[] = ['signals_all', 'tp_alerts'];

    if (isVip) topics.push('signals_vip');

    // Market por defecto al registrarse
    const marketTopic = `market_${market}` as NotificationTopic;
    topics.push(marketTopic);

    await this.subscribeToTopics(token, topics);
    this.logger.log(`Default topics applied for new token (vip=${isVip})`);
  }

  // ── Primitivos ────────────────────────────────────────────────────────────

  private async subscribeToTopics(
    token: string,
    topics: NotificationTopic[],
  ): Promise<void> {
    if (topics.length === 0) return;

    for (const topic of topics) {
      try {
        await this.messaging.subscribeToTopic([token], topic);
        this.logger.debug(`Token subscribed to topic: ${topic}`);
      } catch (error) {
        this.logger.warn(`Failed to subscribe to topic ${topic}`, error);
      }
    }
  }

  private async unsubscribeFromTopics(
    token: string,
    topics: NotificationTopic[],
  ): Promise<void> {
    if (topics.length === 0) return;

    for (const topic of topics) {
      try {
        await this.messaging.unsubscribeFromTopic([token], topic);
        this.logger.debug(`Token unsubscribed from topic: ${topic}`);
      } catch (error) {
        this.logger.warn(`Failed to unsubscribe from topic ${topic}`, error);
      }
    }
  }
}
