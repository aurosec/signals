// ═══════════════════════════════════════════════════════════════
// src/signals/dlq/dlq.types.ts
//
// Tipos e interfaces del Dead Letter Queue.
// Sin dependencias de NestJS ni de Firebase — TypeScript puro.
//
// DISEÑO:
//   signals/{signalId}/dlq/{eventId}
//
//   El eventId en DLQ es IDÉNTICO al eventId original.
//   Esto garantiza idempotencia: intentar mover el mismo evento
//   dos veces actualiza el registro existente, no crea duplicados.
// ═══════════════════════════════════════════════════════════════

// ── Estados del ciclo de vida de un evento en DLQ ─────────────

export type DlqStatus =
  | 'pending'    // Esperando primer retry (recién llegado)
  | 'retrying'   // Retry en progreso ahora mismo
  | 'resolved'   // Procesado exitosamente — terminal
  | 'exhausted'; // Agotó todos los intentos — requiere intervención manual

// ── Registro en Firestore ──────────────────────────────────────

export interface DlqRecord {
  /** Igual al id del SignalEvent original. Clave primaria en Firestore. */
  id: string;

  /** ID de la señal padre. Necesario para queries cross-signal. */
  signalId: string;

  /** Copia inmutable del evento que falló. Nunca se modifica. */
  originalEvent: SerializedSignalEvent;

  /** Estado actual en el ciclo de vida. */
  status: DlqStatus;

  /** Número de intentos realizados. Empieza en 0. */
  retryCount: number;

  /** Límite de reintentos configurado al crear el registro. */
  maxRetries: number;

  /** Información del error más reciente. Se sobreescribe en cada reintento. */
  error: DlqError;

  /** Cuándo está permitido el siguiente reintento (backoff exponencial). */
  nextRetryAt: Date;

  /** Cuándo se hizo el último reintento. Null si nunca se ha reintentado. */
  lastRetryAt: Date | null;

  /** Solo presente cuando status === 'resolved'. */
  resolvedAt?: Date;

  /** 'system:auto-retry' | 'admin:{uid}'. */
  resolvedBy?: string;

  /** Contexto adicional para debugging (qué estaba haciendo el sistema). */
  context?: Record<string, unknown>;
}

export interface DlqError {
  message: string;
  stack?: string;
  /** Código de error de Firebase o código interno. */
  code?: string;
  /** Timestamp del momento en que ocurrió el error. */
  at: Date;
}

// ── Evento serializable para Firestore ────────────────────────
// SignalEvent puede tener Timestamps de Firestore — necesitamos
// una versión serializable para guardar como snapshot en DLQ.

export interface SerializedSignalEvent {
  id: string;
  signalId: string;
  type: string;
  data: Record<string, unknown>;
  createdAt: string; // ISO string — no Timestamp de Firestore
  createdBy: string;
  version: number;
}

// ── DTOs de respuesta para el Admin Panel ─────────────────────

export interface DlqSummary {
  total: number;
  byStatus: Record<DlqStatus, number>;
  oldestPendingAt?: Date;
}

export interface RetryResult {
  success: boolean;
  eventId: string;
  signalId: string;
  error?: string;
  newStatus?: DlqStatus;
}

// ── Configuración ─────────────────────────────────────────────

export interface DlqConfig {
  /** Máximo de reintentos antes de pasar a 'exhausted'. Default: 3. */
  maxRetries: number;

  /** Delay base en ms para backoff exponencial. Default: 30_000 (30s). */
  baseRetryDelayMs: number;

  /** Factor multiplicador del backoff. Default: 2. */
  backoffMultiplier: number;
}

export const DEFAULT_DLQ_CONFIG: DlqConfig = {
  maxRetries: 3,
  baseRetryDelayMs: 30_000,
  backoffMultiplier: 2,
};

// ── Helpers de cálculo ────────────────────────────────────────

/**
 * Calcula el delay del próximo reintento con backoff exponencial.
 *
 * Ejemplo con defaults (base=30s, factor=2):
 *   retryCount=0 → 30s
 *   retryCount=1 → 60s
 *   retryCount=2 → 120s
 */
export function calculateNextRetryDelay(
  retryCount: number,
  config: DlqConfig = DEFAULT_DLQ_CONFIG,
): number {
  return config.baseRetryDelayMs * Math.pow(config.backoffMultiplier, retryCount);
}

/**
 * Determina el nuevo status después de un reintento fallido.
 */
export function nextStatusAfterFailure(
  retryCount: number,
  maxRetries: number,
): DlqStatus {
  return retryCount >= maxRetries ? 'exhausted' : 'pending';
}
