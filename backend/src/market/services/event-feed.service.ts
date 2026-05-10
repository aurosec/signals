// src/market/services/event-feed.service.ts
//
// Orquesta los proveedores, cachea en Redis (TTL 1h para externos,
// 5min para admin), deduplica por ID y almacena en Firestore para
// persistencia y acceso offline.

import { Injectable, Logger, Inject } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { EventFeedFactory } from '../providers/event-feed.provider';
import { EconomicEvent, ImpactLevel } from '../types/market.types';
import { REDIS_CLIENT } from '../../shared/redis/redis.tokens';

import type Redis from 'ioredis';

const CACHE_KEY_PREFIX = 'market:events:';
const CACHE_TTL_EXTERNAL = 3600;  // 1 hora para eventos externos

@Injectable()
export class EventFeedService {
  private readonly logger = new Logger(EventFeedService.name);
  private readonly db = getFirestore();

  constructor(
    private readonly factory: EventFeedFactory,
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
  ) {}

  // ── Cron: sincronizar eventos cada hora ───────────────────────────────────
  // Evita depender del request del usuario para la actualización
  @Cron(CronExpression.EVERY_HOUR)
  async syncEvents(): Promise<void> {
    this.logger.log('Syncing economic events from providers...');

    const from = new Date();
    const to = new Date();
    to.setDate(to.getDate() + 7); // Próximos 7 días

    await this.fetchAndCache(from, to);
  }

  // ── API pública ───────────────────────────────────────────────────────────

  // Obtiene eventos para un rango de fechas.
  // 1. Intenta Redis (cache caliente)
  // 2. Si miss → fetch de proveedores → cachear → retornar
  async getEvents(from: Date, to: Date): Promise<EconomicEvent[]> {
    const cacheKey = `${CACHE_KEY_PREFIX}${this._dateKey(from)}_${this._dateKey(to)}`;

    // Intentar cache
    try {
      const cached = await this.redis.get(cacheKey);
      if (cached) {
        this.logger.debug(`Cache hit: ${cacheKey}`);
        return JSON.parse(cached);
      }
    } catch (err) {
      this.logger.warn(`Redis read failed, falling back to fetch: ${err.message}`);
    }

    return this.fetchAndCache(from, to);
  }

  // Eventos de hoy — helper para el endpoint más común
  async getTodayEvents(): Promise<EconomicEvent[]> {
    const from = new Date();
    from.setHours(0, 0, 0, 0);
    const to = new Date();
    to.setHours(23, 59, 59, 999);
    return this.getEvents(from, to);
  }

  // Eventos de la semana
  async getWeekEvents(): Promise<EconomicEvent[]> {
    const from = new Date();
    from.setHours(0, 0, 0, 0);
    const to = new Date();
    to.setDate(to.getDate() + 6);
    to.setHours(23, 59, 59, 999);
    return this.getEvents(from, to);
  }

  // Solo eventos de alto impacto — los más importantes para trading
  async getHighImpactEvents(days = 7): Promise<EconomicEvent[]> {
    const from = new Date();
    const to = new Date();
    to.setDate(to.getDate() + days);
    const events = await this.getEvents(from, to);
    return events.filter((e) => e.impact === ImpactLevel.HIGH);
  }

  // Eventos que afectan una moneda específica
  async getEventsForCurrency(currency: string, days = 3): Promise<EconomicEvent[]> {
    const from = new Date();
    const to = new Date();
    to.setDate(to.getDate() + days);
    const events = await this.getEvents(from, to);
    return events.filter((e) => e.currency === currency.toUpperCase());
  }

  // Eventos próximos en X minutos — para alertas del ContextEngine
  async getUpcomingEvents(withinMinutes: number): Promise<EconomicEvent[]> {
    const now = new Date();
    const until = new Date(now.getTime() + withinMinutes * 60 * 1000);
    const events = await this.getEvents(now, until);

    // Solo los que no han ocurrido y son de hoy
    return events.filter(
      (e) => !e.isReleased && e.scheduledAt > now && e.scheduledAt <= until,
    );
  }

  // ── Admin: CRUD de eventos manuales ───────────────────────────────────────

  async createAdminEvent(
    event: Omit<EconomicEvent, 'id' | 'createdAt' | 'updatedAt' | 'source' | 'isReleased'>,
  ): Promise<EconomicEvent> {
    const now = new Date();
    const newEvent: EconomicEvent = {
      ...event,
      id: `admin_${Date.now()}`,
      source: 'admin',
      isReleased: false,
      createdAt: now,
      updatedAt: now,
    };

    await this.db.collection('market_events').doc(newEvent.id).set({
      ...newEvent,
      scheduledAt: Timestamp.fromDate(newEvent.scheduledAt),
      createdAt: Timestamp.fromDate(now),
      updatedAt: Timestamp.fromDate(now),
    });

    // Invalidar cache del rango afectado
    await this._invalidateCacheForDate(newEvent.scheduledAt);
    this.logger.log(`Admin event created: ${newEvent.title}`);

    return newEvent;
  }

  async updateAdminEvent(
    id: string,
    updates: Partial<EconomicEvent>,
  ): Promise<void> {
    const firestoreUpdates: any = { ...updates, updatedAt: Timestamp.now() };

    if (updates.scheduledAt) {
      firestoreUpdates.scheduledAt = Timestamp.fromDate(updates.scheduledAt);
    }

    await this.db.collection('market_events').doc(id).update(firestoreUpdates);
    await this._invalidateCacheForDate(updates.scheduledAt ?? new Date());
    this.logger.log(`Admin event updated: ${id}`);
  }

  async deleteAdminEvent(id: string): Promise<void> {
    await this.db.collection('market_events').doc(id).delete();
    this.logger.log(`Admin event deleted: ${id}`);
  }

  // ── Fetch y cache ─────────────────────────────────────────────────────────

  private async fetchAndCache(from: Date, to: Date): Promise<EconomicEvent[]> {
    const providers = await this.factory.getActiveProviders();
    const allEvents: EconomicEvent[] = [];

    // Fetch paralelo de todos los proveedores activos
    const results = await Promise.allSettled(
      providers.map((p) => p.fetchEvents(from, to)),
    );

    for (const result of results) {
      if (result.status === 'fulfilled') {
        allEvents.push(...result.value);
      }
    }

    // Deduplicar por ID (un evento del admin puede solapar con uno externo)
    const deduped = this._deduplicate(allEvents);

    // Ordenar por fecha
    deduped.sort((a, b) => a.scheduledAt.getTime() - b.scheduledAt.getTime());

    // Cachear en Redis
    const cacheKey = `${CACHE_KEY_PREFIX}${this._dateKey(from)}_${this._dateKey(to)}`;
    try {
      await this.redis.setex(cacheKey, CACHE_TTL_EXTERNAL, JSON.stringify(deduped));
    } catch (err) {
      this.logger.warn(`Redis write failed: ${err.message}`);
    }

    // Persistir en Firestore (para acceso offline y historial)
    await this._persistToFirestore(deduped);

    this.logger.log(`Fetched ${deduped.length} events (${from.toDateString()} → ${to.toDateString()})`);
    return deduped;
  }

  private _deduplicate(events: EconomicEvent[]): EconomicEvent[] {
    // Admin events tienen prioridad sobre externos (mismo título + fecha = mismo evento)
    const seen = new Map<string, EconomicEvent>();

    // Primero los de admin (prioridad)
    const adminFirst = [
      ...events.filter((e) => e.source === 'admin'),
      ...events.filter((e) => e.source !== 'admin'),
    ];

    for (const event of adminFirst) {
      if (!seen.has(event.id)) {
        seen.set(event.id, event);
      }
    }

    return Array.from(seen.values());
  }

  private async _persistToFirestore(events: EconomicEvent[]): Promise<void> {
    // Solo persistir eventos de fuentes externas — los de admin ya están en Firestore
    const external = events.filter((e) => e.source !== 'admin');
    if (external.length === 0) return;

    // Batch write — máximo 500 por batch en Firestore
    const BATCH_SIZE = 499;
    for (let i = 0; i < external.length; i += BATCH_SIZE) {
      const batch = this.db.batch();
      const chunk = external.slice(i, i + BATCH_SIZE);

      for (const event of chunk) {
        const ref = this.db.collection('market_events').doc(event.id);
        batch.set(ref, {
          ...event,
          scheduledAt: Timestamp.fromDate(event.scheduledAt),
          createdAt: Timestamp.fromDate(event.createdAt),
          updatedAt: Timestamp.fromDate(event.updatedAt),
        }, { merge: true }); // merge: true → no sobreescribe campos de admin
      }

      await batch.commit();
    }
  }

  private async _invalidateCacheForDate(date: Date): Promise<void> {
    // Patrón de invalidación: buscar keys que contengan la fecha del evento
    const pattern = `${CACHE_KEY_PREFIX}${this._dateKey(date)}*`;
    try {
      const keys = await this.redis.keys(pattern);
      if (keys.length > 0) {
        await this.redis.del(...keys);
      }
    } catch (err) {
      this.logger.warn(`Cache invalidation failed: ${err.message}`);
    }
  }

  private _dateKey(date: Date): string {
    return date.toISOString().split('T')[0]; // "2025-01-15"
  }
}
