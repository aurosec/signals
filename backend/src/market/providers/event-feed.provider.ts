// src/market/providers/event-feed.provider.ts
//
// Capa de abstracción del proveedor de eventos económicos.
// Nuevos proveedores = implementar IEventFeedProvider + registrar en EventFeedFactory.
// El resto del sistema no cambia.

import { Injectable, Logger, Inject } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { ConfigService } from '@nestjs/config';
import { firstValueFrom } from 'rxjs';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { ulid } from 'ulid';
import {
  EconomicEvent,
  ImpactLevel,
  EventCategory,
} from '../types/market.types';

// ════════════════════════════════════════════════════════════════
// INTERFAZ — Contrato que todo proveedor debe cumplir
// Extensible: en el futuro puedes agregar Finnhub, Bloomberg, etc.
// ════════════════════════════════════════════════════════════════

export interface IEventFeedProvider {
  readonly name: string;
  fetchEvents(from: Date, to: Date): Promise<EconomicEvent[]>;
}

// ════════════════════════════════════════════════════════════════
// PROVEEDOR: TradingEconomics API
// Docs: https://tradingeconomics.com/api/
// ════════════════════════════════════════════════════════════════

@Injectable()
export class TradingEconomicsProvider implements IEventFeedProvider {
  readonly name = 'trading_economics';
  private readonly logger = new Logger(TradingEconomicsProvider.name);
  private readonly baseUrl = 'https://api.tradingeconomics.com';

  constructor(
    private readonly http: HttpService,
    @Inject('TRADING_ECONOMICS_API_KEY') private readonly apiKey: string,
  ) {}

  async fetchEvents(from: Date, to: Date): Promise<EconomicEvent[]> {
    try {
      const fromStr = from.toISOString().split('T')[0]; // YYYY-MM-DD
      const toStr = to.toISOString().split('T')[0];

      // TradingEconomics endpoint de calendario
      const url = `${this.baseUrl}/calendar/country/all/${fromStr}/${toStr}?c=${this.apiKey}&f=json`;

      const response = await firstValueFrom(this.http.get(url));
      const raw: any[] = response.data ?? [];

      return raw.map((item) => this._normalize(item));
    } catch (error) {
      this.logger.error(`TradingEconomics fetch failed: ${error.message}`);
      return [];
    }
  }

  // Mapear respuesta de TradingEconomics → EconomicEvent estándar
  private _normalize(item: any): EconomicEvent {
    return {
      id: `te_${item.CalendarId ?? ulid()}`,
      title: item.Event ?? 'Unknown Event',
      country: item.Country ?? '',
      currency: this._currencyFromCountry(item.Country),
      impact: this._parseImpact(item.Importance),
      category: this._parseCategory(item.Category),
      scheduledAt: new Date(item.Date),
      forecast: item.Forecast ?? undefined,
      previous: item.Previous ?? undefined,
      actual: item.Actual ?? undefined,
      unit: item.Unit ?? undefined,
      description: item.Description ?? undefined,
      source: 'trading_economics',
      isReleased: item.Actual !== null && item.Actual !== undefined,
      createdAt: new Date(),
      updatedAt: new Date(),
    };
  }

  private _parseImpact(importance: number): ImpactLevel {
    if (importance >= 3) return ImpactLevel.HIGH;
    if (importance === 2) return ImpactLevel.MEDIUM;
    return ImpactLevel.LOW;
  }

  private _parseCategory(cat: string): EventCategory {
    const lower = (cat ?? '').toLowerCase();
    if (lower.includes('rate') || lower.includes('interest')) return EventCategory.INTEREST_RATE;
    if (lower.includes('cpi') || lower.includes('inflation') || lower.includes('pce')) return EventCategory.INFLATION;
    if (lower.includes('nfp') || lower.includes('employ') || lower.includes('jobs')) return EventCategory.EMPLOYMENT;
    if (lower.includes('gdp') || lower.includes('growth')) return EventCategory.GROWTH;
    if (lower.includes('pmi') || lower.includes('manufact')) return EventCategory.MANUFACTURING;
    if (lower.includes('housing') || lower.includes('home') || lower.includes('building')) return EventCategory.HOUSING;
    if (lower.includes('trade') || lower.includes('balance')) return EventCategory.TRADE;
    if (lower.includes('consumer') || lower.includes('confidence')) return EventCategory.CONSUMER;
    if (lower.includes('speech') || lower.includes('powell') || lower.includes('lagarde')) return EventCategory.SPEECH;
    return EventCategory.OTHER;
  }

  private _currencyFromCountry(country: string): string {
    const map: Record<string, string> = {
      'United States': 'USD', 'Euro Area': 'EUR', 'United Kingdom': 'GBP',
      'Japan': 'JPY', 'Switzerland': 'CHF', 'Canada': 'CAD',
      'Australia': 'AUD', 'New Zealand': 'NZD', 'China': 'CNH',
    };
    return map[country] ?? country?.substring(0, 3).toUpperCase() ?? 'UNK';
  }
}

// ════════════════════════════════════════════════════════════════
// PROVEEDOR: Finnhub API (alternativa gratuita)
// Docs: https://finnhub.io/docs/api/economic-calendar
// ════════════════════════════════════════════════════════════════

@Injectable()
export class FinnhubProvider implements IEventFeedProvider {
  readonly name = 'finnhub';
  private readonly logger = new Logger(FinnhubProvider.name);
  private readonly baseUrl = 'https://finnhub.io/api/v1';

  constructor(
    private readonly http: HttpService,
    @Inject('FINNHUB_API_KEY') private readonly apiKey: string,
  ) {}

  async fetchEvents(from: Date, to: Date): Promise<EconomicEvent[]> {
    try {
      const fromStr = from.toISOString().split('T')[0];
      const toStr = to.toISOString().split('T')[0];
      const url = `${this.baseUrl}/calendar/economic?from=${fromStr}&to=${toStr}&token=${this.apiKey}`;

      const response = await firstValueFrom(this.http.get(url));
      const raw: any[] = response.data?.economicCalendar ?? [];

      return raw.map((item) => this._normalize(item));
    } catch (error) {
      this.logger.error(`Finnhub fetch failed: ${error.message}`);
      return [];
    }
  }

  private _normalize(item: any): EconomicEvent {
    return {
      id: `fh_${item.id ?? ulid()}`,
      title: item.event ?? 'Unknown Event',
      country: item.country ?? '',
      currency: item.unit ?? 'USD',
      impact: item.impact === 'high' ? ImpactLevel.HIGH
             : item.impact === 'medium' ? ImpactLevel.MEDIUM
             : ImpactLevel.LOW,
      category: EventCategory.OTHER, // Finnhub no categoriza — se puede inferir del título
      scheduledAt: new Date(item.time),
      forecast: item.estimate ?? undefined,
      previous: item.prev ?? undefined,
      actual: item.actual ?? undefined,
      source: 'finnhub',
      isReleased: item.actual !== null && item.actual !== undefined,
      createdAt: new Date(),
      updatedAt: new Date(),
    };
  }
}

// ════════════════════════════════════════════════════════════════
// PROVEEDOR: Admin/Manual — eventos creados desde el panel admin
// Guardados en Firestore: market_events/{id}
// El admin puede crear, editar y eliminar eventos manualmente
// ════════════════════════════════════════════════════════════════

@Injectable()
export class AdminEventProvider implements IEventFeedProvider {
  readonly name = 'admin';
  private readonly db = getFirestore();
  private readonly logger = new Logger(AdminEventProvider.name);

  async fetchEvents(from: Date, to: Date): Promise<EconomicEvent[]> {
    try {
      const snap = await this.db
        .collection('market_events')
        .where('source', '==', 'admin')
        .where('scheduledAt', '>=', Timestamp.fromDate(from))
        .where('scheduledAt', '<=', Timestamp.fromDate(to))
        .orderBy('scheduledAt', 'asc')
        .get();

      return snap.docs.map((doc) => {
        const d = doc.data();
        return {
          ...d,
          id: doc.id,
          scheduledAt: (d.scheduledAt as Timestamp).toDate(),
          createdAt: (d.createdAt as Timestamp)?.toDate() ?? new Date(),
          updatedAt: (d.updatedAt as Timestamp)?.toDate() ?? new Date(),
        } as EconomicEvent;
      });
    } catch (error) {
      this.logger.error(`AdminEventProvider fetch failed: ${error.message}`);
      return [];
    }
  }
}

// ════════════════════════════════════════════════════════════════
// FACTORY — Selecciona el proveedor activo según configuración
// La configuración activa se lee de Firestore (feature flags)
// El admin panel puede cambiar el proveedor sin redeploy
// ════════════════════════════════════════════════════════════════

@Injectable()
export class EventFeedFactory {
  private readonly db = getFirestore();
  private readonly logger = new Logger(EventFeedFactory.name);

  constructor(
    private readonly tradingEconomics: TradingEconomicsProvider,
    private readonly finnhub: FinnhubProvider,
    private readonly admin: AdminEventProvider,
  ) {}

  // Retorna los proveedores activos en orden de prioridad.
  // Los eventos del admin SIEMPRE se incluyen (complementan a los externos).
  async getActiveProviders(): Promise<IEventFeedProvider[]> {
    const config = await this._loadConfig();
    const providers: IEventFeedProvider[] = [];

    // Proveedor externo principal
    if (config.primaryProvider === 'trading_economics') {
      providers.push(this.tradingEconomics);
    } else if (config.primaryProvider === 'finnhub') {
      providers.push(this.finnhub);
    }

    // Los eventos manuales del admin siempre se incluyen
    providers.push(this.admin);

    this.logger.debug(`Active providers: ${providers.map(p => p.name).join(', ')}`);
    return providers;
  }

  private async _loadConfig(): Promise<{ primaryProvider: string }> {
    try {
      const doc = await this.db
        .collection('app_config')
        .doc('market_settings')
        .get();

      return {
        primaryProvider: doc.data()?.primaryEventProvider ?? 'trading_economics',
      };
    } catch {
      // Fallback seguro
      return { primaryProvider: 'trading_economics' };
    }
  }
}
