// ═══════════════════════════════════════════════════════════════
// src/signals/projections/snapshot.types.ts
//
// Tipos del sistema de snapshots. TypeScript puro — sin NestJS,
// sin Firebase, sin Redis. Fácil de testear en aislamiento.
// ═══════════════════════════════════════════════════════════════

// ── El estado proyectado de una señal ─────────────────────────
// Este es el tipo que se cachea en Redis.
// Debe ser completamente serializable a JSON — sin Timestamps
// de Firestore, sin objetos circulares.
//
// Ajusta los campos según tu SignalProjection real.
// Los marcamos como Record<string, unknown> para no acoplar
// SnapshotService a la estructura interna de SignalProjection.
export type SerializableProjection = Record<string, unknown>;

// ── Estructura guardada en Redis ───────────────────────────────
export interface ProjectionSnapshot {
  /** ID de la señal. */
  signalId: string;

  /**
   * Número del último evento incluido en este snapshot.
   * Al leer, filtramos los eventos con version > este número.
   */
  version: number;

  /** Estado proyectado serializado. */
  state: SerializableProjection;

  /** Cuándo se creó este snapshot (para debugging). */
  createdAt: string; // ISO string — JSON serializable

  /** TTL configurado al momento de guardar (solo informativo). */
  ttlSeconds: number;
}

// ── Resultado de buscar un snapshot ───────────────────────────
export interface SnapshotLookup {
  /** true si se encontró snapshot válido en Redis. */
  found: boolean;

  /** El snapshot, si encontrado. */
  snapshot?: ProjectionSnapshot;
}

// ── Resultado de aplicar snapshot al replay ───────────────────
export interface ReplayContext {
  /**
   * Estado base desde el que empezar el reduce.
   * Si hay snapshot: el estado del snapshot.
   * Si no: un objeto vacío (replay desde cero).
   */
  baseState: SerializableProjection;

  /**
   * Versión del último evento incluido en baseState.
   * Si no hay snapshot: 0 (aplicar todos los eventos).
   */
  fromVersion: number;

  /** Para métricas — saber si el cache fue útil. */
  snapshotUsed: boolean;
}

// ── Configuración ─────────────────────────────────────────────
export interface SnapshotConfig {
  /**
   * Crear snapshot cada N eventos procesados.
   * Ejemplo: 50 → snapshot en versiones 50, 100, 150...
   */
  intervalEvents: number;

  /** TTL del snapshot en Redis, en segundos. */
  ttlSeconds: number;

  /**
   * Prefijo de clave en Redis.
   * Formato final: {prefix}:{signalId}:{version}
   */
  keyPrefix: string;
}

export const DEFAULT_SNAPSHOT_CONFIG: SnapshotConfig = {
  intervalEvents: 50,
  ttlSeconds: 3_600, // 1 hora
  keyPrefix: 'snap:sig',
};

// ── Helpers puros ─────────────────────────────────────────────

/**
 * Determina si debería crearse un snapshot dado el total de eventos.
 *
 * @param totalEvents Número total de eventos de la señal (incluido el actual).
 * @param interval    Cada cuántos eventos crear snapshot.
 *
 * @example
 * shouldSnapshot(50, 50)  → true   (exactamente el intervalo)
 * shouldSnapshot(51, 50)  → false
 * shouldSnapshot(100, 50) → true
 * shouldSnapshot(0, 50)   → false  (sin eventos, no crear)
 */
export function shouldSnapshot(totalEvents: number, interval: number): boolean {
  if (totalEvents <= 0) return false;
  return totalEvents % interval === 0;
}

/**
 * Construye la clave Redis para un snapshot.
 * Incluir la versión en la clave nos permite:
 *   1. Leer la versión más reciente buscando por patrón.
 *   2. Invalidar solo versiones antiguas sin borrar el último.
 */
export function buildSnapshotKey(
  prefix: string,
  signalId: string,
  version: number,
): string {
  return `${prefix}:${signalId}:${version}`;
}

/**
 * Construye el patrón de búsqueda para todas las versiones de una señal.
 * Usado con KEYS o SCAN para encontrar el snapshot más reciente.
 */
export function buildSnapshotPattern(prefix: string, signalId: string): string {
  return `${prefix}:${signalId}:*`;
}
