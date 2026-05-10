// src/market/types/market.types.ts
//
// Tipos centrales del módulo de mercado.
// Sin dependencias de NestJS — TypeScript puro.
// Diseñado para ser extensible: nuevos proveedores, nuevos mercados,
// futura integración con ML sin romper la interfaz pública.

// ════════════════════════════════════════════════════════════════
// ECONOMIC EVENT — Entidad central del calendario
// ════════════════════════════════════════════════════════════════

export enum ImpactLevel {
  LOW    = 'low',
  MEDIUM = 'medium',
  HIGH   = 'high',
}

export enum EventCategory {
  INTEREST_RATE  = 'interest_rate',   // FED, BCE, BOJ decisions
  INFLATION      = 'inflation',       // CPI, PCE, PPI
  EMPLOYMENT     = 'employment',      // NFP, Unemployment, ADP
  GROWTH         = 'growth',          // GDP, Retail Sales
  MANUFACTURING  = 'manufacturing',   // PMI, ISM
  HOUSING        = 'housing',         // Building Permits, Existing Home Sales
  TRADE          = 'trade',           // Trade Balance
  CONSUMER       = 'consumer',        // Consumer Confidence, Sentiment
  SPEECH         = 'speech',          // Powell speech, Lagarde, etc.
  OTHER          = 'other',
}

export interface EconomicEvent {
  id: string;                    // UUID estable — mismo evento = mismo ID
  title: string;                 // "Non-Farm Payrolls"
  country: string;               // "US", "EU", "UK", "JP"
  currency: string;              // "USD", "EUR", "GBP", "JPY"
  impact: ImpactLevel;
  category: EventCategory;
  scheduledAt: Date;             // UTC
  forecast?: number | string;    // Puede ser "3.1%" o 210 (K)
  previous?: number | string;
  actual?: number | string;      // null mientras no haya ocurrido
  unit?: string;                 // "K", "%", "B"
  description?: string;          // Descripción corta para la UI
  source: string;                // "trading_economics" | "admin" | "manual"
  isReleased: boolean;           // true cuando actual está disponible
  createdAt: Date;
  updatedAt: Date;
}

// ════════════════════════════════════════════════════════════════
// CONTEXT ALERT — Output del ContextEngine
// Generado cuando un evento afecta una señal activa
// ════════════════════════════════════════════════════════════════

export enum RiskLevel {
  CRITICAL = 'critical',   // El evento puede cerrar la operación (SL hit)
  HIGH     = 'high',       // Alto impacto en la dirección de la señal
  MEDIUM   = 'medium',     // Impacto moderado, posible retroceso
  LOW      = 'low',        // Impacto leve, timeframe largo absorbe
  NEUTRAL  = 'neutral',    // El evento no afecta significativamente
}

export interface SignalContext {
  signalId: string;
  pair: string;              // "EUR/USD"
  direction: 'buy' | 'sell';
  timeframe: string;         // "H4", "D1", "W1"
  entryPrice: number;
  currentPrice?: number;
  stopLoss: number;
  status: string;
  hitsCount: number;         // TPs ya alcanzados
}

export interface ContextualAlert {
  eventId: string;
  signal: SignalContext;
  riskLevel: RiskLevel;
  // Mensaje inteligente generado por el ContextEngine
  // Ejemplo: "CPI alto → USD se fortalece → perjudica tu EURUSD LONG"
  headline: string;
  detail: string;
  recommendation: string;
  // Metadata para extensión futura (ML, sentiment, etc.)
  reasoning: ContextReasoning;
  generatedAt: Date;
}

// Trazabilidad del razonamiento — crucial para debugging y futura extensión con ML
export interface ContextReasoning {
  currencyImpact: 'direct' | 'indirect' | 'none';
  directionAlignment: 'favorable' | 'adverse' | 'neutral';
  timeframeWeight: number;   // 0.0-1.0: más bajo = timeframe largo, menos urgencia
  profitProtection: number;  // 0.0-1.0: cuánto profit ya está asegurado
  // Para futura integración con ML:
  // mlScore?: number;
  // historicalCorrelation?: number;
  // sentimentScore?: number;
}

// ════════════════════════════════════════════════════════════════
// CURRENCY IMPACT MAP — qué monedas afecta cada evento
// Datos estáticos extensibles desde admin panel
// ════════════════════════════════════════════════════════════════

// Pares que contienen una moneda — para cruzar con señales activas
export const CURRENCY_PAIRS: Record<string, string[]> = {
  USD: ['EUR/USD', 'GBP/USD', 'USD/JPY', 'USD/CHF', 'USD/CAD',
        'AUD/USD', 'NZD/USD', 'XAU/USD', 'BTC/USD', 'ETH/USD'],
  EUR: ['EUR/USD', 'EUR/JPY', 'EUR/GBP', 'EUR/CHF', 'EUR/CAD'],
  GBP: ['GBP/USD', 'GBP/JPY', 'EUR/GBP', 'GBP/CHF', 'GBP/CAD'],
  JPY: ['USD/JPY', 'EUR/JPY', 'GBP/JPY', 'AUD/JPY', 'CHF/JPY'],
  CHF: ['USD/CHF', 'EUR/CHF', 'GBP/CHF', 'CHF/JPY'],
  CAD: ['USD/CAD', 'EUR/CAD', 'GBP/CAD', 'AUD/CAD'],
  AUD: ['AUD/USD', 'AUD/JPY', 'EUR/AUD', 'GBP/AUD', 'AUD/CAD'],
  NZD: ['NZD/USD', 'NZD/JPY', 'EUR/NZD', 'GBP/NZD', 'AUD/NZD'],
  // Crypto — afectados principalmente por eventos macro USD
  BTC: ['BTC/USD', 'BTC/USDT'],
  ETH: ['ETH/USD', 'ETH/USDT'],
};

// Dirección esperada del impacto: si el dato es MEJOR de lo esperado
// resultado: 'strengthen' = la moneda se fortalece
// Esta lógica es la base del ContextEngine y es extensible
export type ImpactDirection = 'strengthen' | 'weaken' | 'volatile' | 'unknown';

export interface CategoryImpact {
  strongerThanForecast: ImpactDirection;
  weakerThanForecast: ImpactDirection;
  description: string;
}

export const CATEGORY_IMPACT: Record<EventCategory, CategoryImpact> = {
  [EventCategory.INTEREST_RATE]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'Tasas más altas atraen capital extranjero → moneda se fortalece',
  },
  [EventCategory.INFLATION]: {
    strongerThanForecast: 'volatile', // Depende de si el banco central reaccionará
    weakerThanForecast: 'strengthen', // Menor inflación = menor presión al banco central
    description: 'CPI alto puede presionar al banco central a subir tasas',
  },
  [EventCategory.EMPLOYMENT]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'Más empleo = economía fuerte = moneda fuerte',
  },
  [EventCategory.GROWTH]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'GDP alto = economía saludable',
  },
  [EventCategory.MANUFACTURING]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'PMI alto = expansión del sector manufacturero',
  },
  [EventCategory.HOUSING]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'Vivienda fuerte = consumo fuerte = economía saludable',
  },
  [EventCategory.TRADE]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'Superávit comercial = más demanda de la moneda local',
  },
  [EventCategory.CONSUMER]: {
    strongerThanForecast: 'strengthen',
    weakerThanForecast: 'weaken',
    description: 'Confianza alta = gasto futuro = economía fuerte',
  },
  [EventCategory.SPEECH]: {
    strongerThanForecast: 'volatile',
    weakerThanForecast: 'volatile',
    description: 'Discursos generan volatilidad según el tono hawkish/dovish',
  },
  [EventCategory.OTHER]: {
    strongerThanForecast: 'unknown',
    weakerThanForecast: 'unknown',
    description: 'Impacto variable',
  },
};

// Peso del timeframe en el riesgo — swap completo en el futuro con ML
// Timeframes cortos son MÁS sensibles a eventos económicos
export const TIMEFRAME_RISK_WEIGHT: Record<string, number> = {
  M1:  1.0,   // Scalp — máxima sensibilidad
  M5:  0.95,
  M15: 0.85,
  M30: 0.75,
  H1:  0.65,
  H4:  0.50,  // Intraday moderado
  H8:  0.40,
  D1:  0.25,  // Swing — absorbe movimientos cortos
  W1:  0.10,  // Posicional — el evento es ruido a largo plazo
  MN:  0.05,  // Mensual — prácticamente inmune a eventos puntuales
};
