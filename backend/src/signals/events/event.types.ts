import { Timestamp } from '@google-cloud/firestore';

export enum SignalEventType {
  SIGNAL_CREATED = 'SIGNAL_CREATED',
  SIGNAL_ACTIVATED = 'SIGNAL_ACTIVATED',
  TP_UPDATED = 'TP_UPDATED',
  TP_HIT = 'TP_HIT',
  TP_ROLL = 'TP_ROLL',
  SL_MOVED_BE = 'SL_MOVED_BE',
  SL_HIT = 'SL_HIT',
  SIGNAL_CANCELLED = 'SIGNAL_CANCELLED',
  MEDIA_ATTACHED = 'MEDIA_ATTACHED',
  NOTE_ADDED = 'NOTE_ADDED',
  TARGET_COMPLETE = 'TARGET_COMPLETE',
  
  // -- Nuevos --
  SL_MOVED_TO_BE    = 'SL_MOVED_TO_BE',
  SL_UPDATED        = 'SL_UPDATED',
  TP_PRICE_UPDATED  = 'TP_PRICE_UPDATED',
  TP_ADDED          = 'TP_ADDED',
  TP_REMOVED        = 'TP_REMOVED',
  PARTIAL_CLOSE     = 'PARTIAL_CLOSE',
  SIGNAL_UPDATED    = 'SIGNAL_UPDATED',
}

export enum SignalStatus {
  DRAFT = 'draft',
  ACTIVE = 'active',
  IN_PROFIT = 'in_profit',
  BREAKEVEN = 'breakeven',
  TP_HIT_PARTIAL = 'tp_hit_partial',
  CLOSED_PROFIT = 'closed_profit',
  CLOSED_LOSS = 'closed_loss',
  CANCELLED = 'cancelled',
}

export interface SignalEvent {
  id: string;                    // ULID
  signalId: string;
  type: SignalEventType;
  data: Record<string, any>;
  createdAt: Timestamp;
  createdBy: string;
  source: 'admin_panel' | 'automation' | 'price_feed';
  processed: boolean;
  version: number;
  metadata?: {
    priceAtEvent?: number;
    binanceTimestamp?: number;
    ruleTriggered?: string;
    previousState?: Record<string, any>;
    nextState?: Record<string, any>;
  };
}

export interface SignalProjection {
  id: string;
  createdAt: Timestamp;
  createdBy: string;
  
  // Trading config (inmutable)
  symbol: string;
  market: 'crypto' | 'forex' | 'indices';
  direction: 'long' | 'short';
  entryPrice: number;
  leverage: number;
  takeProfits: {
    tp1: { price: number; percent: number };
    tp2: { price: number; percent: number };
    tp3: { price: number; percent: number };
  };
  stopLoss: { price: number; percent: number };
  
  // Estado derivado (proyectado)
  status: SignalStatus;
  currentPrice: number;
  activeTP: 'tp1' | 'tp2' | 'tp3' | null;
  currentSL: number;
  pnlPercent: number;
  
  // UI metadata
  title: string;
  analysis: string;
  chartImageUrl?: string;
  adminNote?: string;
  lastEventType?: SignalEventType;
  eventCount: number;
  
  // Access control
  tier: 'free' | 'vip' | 'premium';
  visibleTo: string[];
  
  // System
  updatedAt: Timestamp;
  version: number;
}
// El EventStoreService valida contra estos tipos antes de hacer append().

export interface SlMovedToBePayload {
  originalSl: number;
  newSl: number;           // = entryPrice
  entryPrice: number;
  pair: string;
  market: string;
  isVip: boolean;
  sendNotification: boolean;
  movedBy: string;         // uid del admin
}

export interface SlUpdatedPayload {
  previousSl: number;
  newSl: number;
  pair: string;
  market: string;
  isVip: boolean;
  sendNotification: boolean;
  updatedBy: string;
  reason?: string;         // "rolling_sl" | "risk_management" | "manual"
}

export interface TpPriceUpdatedPayload {
  tpIndex: number;         // 1, 2, 3
  previousPrice: number;
  newPrice: number;
  newPercentage: number;
  pair: string;
  market: string;
  isVip: boolean;
  sendNotification: boolean;
  updatedBy: string;
}

export interface TpAddedPayload {
  tpIndex: number;         // El nuevo TP (ej: 4)
  price: number;
  percentage: number;
  pair: string;
  market: string;
  isVip: boolean;
  sendNotification: boolean;
  addedBy: string;
}

export interface TpRemovedPayload {
  tpIndex: number;
  removedBy: string;
  pair: string;
}

export interface PartialClosePayload {
  percentage: number;      // % de la posición a cerrar (ej: 50)
  closePrice: number;
  profitPercent: number;
  pair: string;
  market: string;
  isVip: boolean;
  sendNotification: boolean;
  closedBy: string;
  reason?: string;
}

export interface SignalUpdatedPayload {
  analysis?: string;
  imageUrl?: string;
  isVip?: boolean;
  updatedBy: string;
  // Campos que NO se pueden editar vía SIGNAL_UPDATED
  // (pair, direction, entryPrice → son inmutables una vez creados)
}

export interface SignalActivatedPayload {
  activatedBy: string;
  activatedAt: string;     // ISO string
  pair: string;
  market: string;
}

// ── Constantes de notificación ────────────────────────────────────────────────
// Eventos que PUEDEN enviar notificación push.
// El admin panel envía sendNotification: boolean en el payload.
// El NotificationWorker verifica payload.sendNotification antes de encolar.

export const OPTIONALLY_NOTIFIABLE_EVENTS = new Set<SignalEventType>([
  SignalEventType.SL_MOVED_TO_BE,
  SignalEventType.SL_UPDATED,
  SignalEventType.TP_PRICE_UPDATED,
  SignalEventType.TP_ADDED,
  SignalEventType.PARTIAL_CLOSE,
]);

// Eventos que SIEMPRE notifican (sin opción de desactivar)
export const ALWAYS_NOTIFIABLE_EVENTS = new Set<SignalEventType>([
  SignalEventType.SIGNAL_CREATED,
  SignalEventType.TP_HIT,
  SignalEventType.SL_HIT,
  SignalEventType.TARGET_COMPLETE,
  SignalEventType.SIGNAL_CANCELLED,
]);
