// src/market/services/context.engine.ts
//
// El cerebro del módulo de mercado.
// Cruza eventos económicos próximos con señales activas y genera
// alertas contextuales inteligentes.
//
// Diseñado para extensión futura:
//   - El método analyze() tiene una interfaz estable
//   - Los cálculos internos pueden reemplazarse con ML sin cambiar la API
//   - El ContextReasoning documenta el razonamiento para trazabilidad

import { Injectable, Logger } from '@nestjs/common';
import { getFirestore } from 'firebase-admin/firestore';
import {
  EconomicEvent,
  ImpactLevel,
  ContextualAlert,
  SignalContext,
  RiskLevel,
  ContextReasoning,
  CURRENCY_PAIRS,
  CATEGORY_IMPACT,
  TIMEFRAME_RISK_WEIGHT,
  ImpactDirection,
} from '../types/market.types';

// Normalizar timeframe a key del TIMEFRAME_RISK_WEIGHT
// Acepta: "H4", "h4", "4h", "1D", "d1", etc.
function normalizeTimeframe(raw: string): string {
  const cleaned = raw?.toUpperCase().replace(/\s/g, '') ?? 'H1';
  const map: Record<string, string> = {
    '1M': 'M1', '5M': 'M5', '15M': 'M15', '30M': 'M30',
    'M1': 'M1', 'M5': 'M5', 'M15': 'M15', 'M30': 'M30',
    '1H': 'H1', '4H': 'H4', '8H': 'H8',
    'H1': 'H1', 'H4': 'H4', 'H8': 'H8',
    '1D': 'D1', 'D1': 'D1', 'W1': 'W1', 'MN': 'MN',
  };
  return map[cleaned] ?? 'H1';
}

@Injectable()
export class ContextEngine {
  private readonly logger = new Logger(ContextEngine.name);
  private readonly db = getFirestore();

  // ── API pública ───────────────────────────────────────────────────────────

  /**
   * Genera alertas contextuales para un conjunto de eventos próximos.
   * Cruza cada evento con TODAS las señales activas y retorna solo
   * las combinaciones relevantes (eventos que afectan señales abiertas).
   *
   * @param events Eventos económicos próximos (filtrados por tiempo)
   * @returns Lista de alertas ordenadas por riskLevel DESC
   *
   * // EXTENSIÓN FUTURA: Reemplazar _calculateRisk() con llamada a ML API
   * // sin cambiar la firma de este método.
   */
  async analyze(events: EconomicEvent[]): Promise<ContextualAlert[]> {
    if (events.length === 0) return [];

    // Obtener señales activas de Firestore
    const activeSignals = await this._getActiveSignals();
    if (activeSignals.length === 0) return [];

    const alerts: ContextualAlert[] = [];

    for (const event of events) {
      // Solo procesar eventos de impacto MEDIUM o HIGH
      // Los LOW no justifican alertar al usuario
      if (event.impact === ImpactLevel.LOW) continue;

      const affectedPairs = this._getPairsForCurrency(event.currency);

      for (const signal of activeSignals) {
        // ¿Esta señal opera un par que se ve afectado por el evento?
        const isAffected = affectedPairs.some(
          (p) => this._normalizePair(signal.pair) === this._normalizePair(p),
        );

        if (!isAffected) continue;

        // Generar alerta contextual
        const alert = this._generateAlert(event, signal);
        alerts.push(alert);
      }
    }

    // Ordenar: CRITICAL primero, NEUTRAL último
    return alerts.sort((a, b) =>
      this._riskOrder(b.riskLevel) - this._riskOrder(a.riskLevel),
    );
  }

  /**
   * Analiza UN evento contra UNA señal específica.
   * Usado para deep-links: "¿cómo me afecta el NFP a mi trade de EURUSD?"
   */
  analyzeEventForSignal(event: EconomicEvent, signal: SignalContext): ContextualAlert {
    return this._generateAlert(event, signal);
  }

  // ── Generación de alerta ──────────────────────────────────────────────────

  private _generateAlert(
    event: EconomicEvent,
    signal: SignalContext,
  ): ContextualAlert {
    const reasoning = this._buildReasoning(event, signal);
    const riskLevel = this._calculateRisk(reasoning, event.impact);
    const { headline, detail, recommendation } = this._buildMessages(
      event,
      signal,
      riskLevel,
      reasoning,
    );

    return {
      eventId: event.id,
      signal,
      riskLevel,
      headline,
      detail,
      recommendation,
      reasoning,
      generatedAt: new Date(),
    };
  }

  // ── Razonamiento ──────────────────────────────────────────────────────────

  /**
   * Construye el objeto ContextReasoning que documenta por qué se llegó
   * a un nivel de riesgo. Crucial para trazabilidad y futura integración ML.
   */
  private _buildReasoning(
    event: EconomicEvent,
    signal: SignalContext,
  ): ContextReasoning {
    const categoryImpact = CATEGORY_IMPACT[event.category];
    const tfKey = normalizeTimeframe(signal.timeframe);
    const timeframeWeight = TIMEFRAME_RISK_WEIGHT[tfKey] ?? 0.5;

    // ¿El impacto esperado del evento va a favor o en contra de la señal?
    // "strengthen" + señal SELL = favorable (la moneda base se fortalece → el precio sube → beneficia SELL en el par inverso)
    // Esta lógica es deliberadamente simple y documentada para reemplazarla con ML
    const expectedImpact: ImpactDirection =
      categoryImpact?.strongerThanForecast ?? 'unknown';

    const directionAlignment = this._calcDirectionAlignment(
      signal.direction,
      signal.pair,
      event.currency,
      expectedImpact,
    );

    // ¿Cuánto profit ya está asegurado? Reduce el riesgo real
    // Si el trader ya tomó TP2 en un swing, el SL puede estar en BE
    const profitProtection = Math.min(signal.hitsCount / 3, 1.0); // Max 1.0

    return {
      currencyImpact: 'direct',
      directionAlignment,
      timeframeWeight,
      profitProtection,
    };
  }

  /**
   * Determina si el impacto esperado del evento es favorable o adverso
   * para la dirección de la señal.
   *
   * Lógica base (extensible con ML):
   * - Evento que fortalece USD + señal SELL en EURUSD = FAVORABLE (precio baja)
   * - Evento que fortalece USD + señal BUY en EURUSD  = ADVERSE (precio sube → SL)
   */
  private _calcDirectionAlignment(
    direction: 'buy' | 'sell',
    pair: string,
    eventCurrency: string,
    expectedImpact: ImpactDirection,
  ): 'favorable' | 'adverse' | 'neutral' {
    if (expectedImpact === 'unknown' || expectedImpact === 'volatile') {
      return 'neutral';
    }

    // Determinar si la moneda del evento es la base o la cotización del par
    const pairClean = pair.replace('/', '').replace('-', '').toUpperCase();
    const currencyClean = eventCurrency.toUpperCase();

    const isBaseCurrency = pairClean.startsWith(currencyClean);  // EUR en EURUSD
    const isQuoteCurrency = pairClean.endsWith(currencyClean);   // USD en EURUSD

    if (!isBaseCurrency && !isQuoteCurrency) return 'neutral';

    // Si la moneda del evento se FORTALECE:
    const currencyStrengthens = expectedImpact === 'strengthen';

    // La moneda base que se fortalece → el precio del par SUBE
    // La moneda cotización que se fortalece → el precio del par BAJA
    const priceDirectionUp = isBaseCurrency ? currencyStrengthens : !currencyStrengthens;

    const isBuy = direction === 'buy';

    // BUY beneficia de precio subiendo, SELL de precio bajando
    if (isBuy && priceDirectionUp) return 'favorable';
    if (!isBuy && !priceDirectionUp) return 'favorable';
    return 'adverse';
  }

  /**
   * Calcula el nivel de riesgo final combinando todos los factores.
   *
   * // PUNTO DE EXTENSIÓN FUTURO: Reemplazar esta función con llamada a modelo ML
   * // que use correlación histórica entre eventos y movimientos de precio.
   */
  private _calculateRisk(
    reasoning: ContextReasoning,
    impact: ImpactLevel,
  ): RiskLevel {
    // Si la dirección es favorable, el riesgo es bajo independientemente del evento
    if (reasoning.directionAlignment === 'favorable') return RiskLevel.LOW;
    if (reasoning.directionAlignment === 'neutral') return RiskLevel.NEUTRAL;

    // Dirección adverse: calcular riesgo real
    const impactScore = impact === ImpactLevel.HIGH ? 1.0 : 0.5;

    // Riesgo ajustado por timeframe y profit ya asegurado
    const adjustedRisk =
      impactScore *
      reasoning.timeframeWeight *
      (1 - reasoning.profitProtection);

    if (adjustedRisk >= 0.7) return RiskLevel.CRITICAL;
    if (adjustedRisk >= 0.4) return RiskLevel.HIGH;
    if (adjustedRisk >= 0.2) return RiskLevel.MEDIUM;
    return RiskLevel.LOW;
  }

  // ── Mensajes inteligentes ─────────────────────────────────────────────────

  /**
   * Genera mensajes en lenguaje natural adaptados al contexto específico.
   * No son textos hardcodeados — se construyen dinámicamente.
   */
  private _buildMessages(
    event: EconomicEvent,
    signal: SignalContext,
    riskLevel: RiskLevel,
    reasoning: ContextReasoning,
  ): { headline: string; detail: string; recommendation: string } {
    const direction = signal.direction === 'buy' ? 'LONG' : 'SHORT';
    const tfKey = normalizeTimeframe(signal.timeframe);
    const isSwing = ['D1', 'W1', 'MN'].includes(tfKey);
    const isScalp = ['M1', 'M5', 'M15'].includes(tfKey);

    const forecastStr = event.forecast
      ? ` (est: ${event.forecast}${event.unit ?? ''})`
      : '';

    // Headline: resumen en una línea
    const impactEmoji = { critical: '🚨', high: '⚠️', medium: '📊', low: '💡', neutral: 'ℹ️' }[riskLevel];
    const headline = `${impactEmoji} ${event.title} en ${this._minutesUntil(event.scheduledAt)}min — Tu ${signal.pair} ${direction}`;

    // Detail: explicación del razonamiento
    let detail = '';
    if (reasoning.directionAlignment === 'adverse') {
      if (isSwing) {
        detail = `${event.currency} podría moverse con ${event.title}${forecastStr}. ` +
          `Tu posición ${direction} en ${signal.pair} en timeframe ${signal.timeframe} ` +
          `absorbe mejor la volatilidad de corto plazo. ` +
          (reasoning.profitProtection > 0
            ? `Con ${Math.round(reasoning.profitProtection * 100)}% de ganancia asegurada, el riesgo real es menor.`
            : `Mantén tu SL actual.`);
      } else if (isScalp) {
        detail = `⚡ ATENCIÓN: ${event.title} puede causar alta volatilidad en segundos. ` +
          `Tu scalp ${direction} en ${signal.pair} está en riesgo directo.`;
      } else {
        detail = `${event.title} podría presionar tu ${direction} en ${signal.pair}. ` +
          `Dato anterior: ${event.previous ?? 'N/A'}${event.unit ?? ''}${forecastStr}.`;
      }
    } else if (reasoning.directionAlignment === 'favorable') {
      detail = `${event.title} podría IMPULSAR tu ${direction} en ${signal.pair}. ` +
        `Considera proteger las ganancias con trailing stop.`;
    } else {
      detail = `${event.title} genera volatilidad pero el impacto en ${signal.pair} ` +
        `es incierto. Monitorea el dato.`;
    }

    // Recommendation: acción concreta
    const recommendation = this._buildRecommendation(riskLevel, signal, isSwing);

    return { headline, detail, recommendation };
  }

  private _buildRecommendation(
    riskLevel: RiskLevel,
    signal: SignalContext,
    isSwing: boolean,
  ): string {
    switch (riskLevel) {
      case RiskLevel.CRITICAL:
        return '🔴 Considera reducir exposición o mover SL a Break Even antes del evento.';
      case RiskLevel.HIGH:
        if (signal.hitsCount > 0) {
          return '🟠 Protege ganancias parciales. Mueve SL al TP anterior alcanzado.';
        }
        return '🟠 Monitorea de cerca. Prepárate para reacción rápida al dato.';
      case RiskLevel.MEDIUM:
        if (isSwing) {
          return '🟡 Posición swing — el evento es ruido a largo plazo. Mantén tu plan.';
        }
        return '🟡 Volatilidad esperada. Considera esperar el evento antes de añadir.';
      case RiskLevel.LOW:
      case RiskLevel.NEUTRAL:
        return '🟢 El evento no representa riesgo significativo para tu operación actual.';
    }
  }

  // ── Utilidades ────────────────────────────────────────────────────────────

  private async _getActiveSignals(): Promise<SignalContext[]> {
    try {
      const snap = await this.db
        .collection('signals')
        .where('status', 'in', ['active', 'tp1Hit', 'tp2Hit', 'tp3Hit'])
        .get();

      return snap.docs.map((doc) => {
        const d = doc.data();
        return {
          signalId: doc.id,
          pair: d.pair,
          direction: d.direction === 'buy' || d.direction === 'long' ? 'buy' : 'sell',
          timeframe: d.timeframe ?? 'H1',
          entryPrice: d.entryPrice,
          currentPrice: d.currentPrice,
          stopLoss: d.stopLoss,
          status: d.status,
          hitsCount: (d.takeProfits ?? []).filter((tp: any) => tp.isHit).length,
        } as SignalContext;
      });
    } catch (error) {
      this.logger.error(`Failed to fetch active signals: ${error.message}`);
      return [];
    }
  }

  private _getPairsForCurrency(currency: string): string[] {
    return CURRENCY_PAIRS[currency.toUpperCase()] ?? [];
  }

  private _normalizePair(pair: string): string {
    return pair.replace('/', '').replace('-', '').toUpperCase();
  }

  private _minutesUntil(date: Date): number {
    return Math.max(0, Math.round((date.getTime() - Date.now()) / 60_000));
  }

  private _riskOrder(risk: RiskLevel): number {
    return { critical: 5, high: 4, medium: 3, low: 2, neutral: 1 }[risk] ?? 0;
  }
}
