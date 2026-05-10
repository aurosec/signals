// ═══════════════════════════════════════════════════════════════
// src/health/health.types.ts
//
// Tipos e interfaces compartidas del módulo de salud.
// Sin dependencias de NestJS — puramente TypeScript.
// ═══════════════════════════════════════════════════════════════

export interface IndicatorResult {
  status: 'up' | 'down';
  latency_ms?: number;
  message?: string;
  code?: string;
}

export interface HealthCheckDetail {
  [key: string]: IndicatorResult;
}

export interface HealthCheckResponse {
  status: 'ok' | 'error';
  timestamp: string;
  uptime_seconds: number;
  details: HealthCheckDetail;
}

export interface LivenessResponse {
  status: 'alive';
  uptime_seconds: number;
  timestamp: string;
  memory_mb: number;
}

export interface ReadinessResponse {
  status: 'ready' | 'not_ready';
  timestamp: string;
  reason?: string;
}

// Tiempo máximo de espera para cada indicador antes de marcar como 'down'
export const INDICATOR_TIMEOUT_MS = 3_000;
