// ═══════════════════════════════════════════════════════════════
// src/metrics/metrics.tokens.ts
//
// Token de inyección del registro Prometheus y constantes
// de nombres de métricas.
//
// Por qué centralizar los nombres:
//   Si cambias un nombre aquí, el compilador te dice exactamente
//   qué servicios lo usan. Con strings dispersos por el código
//   un typo silencioso rompe dashboards en producción.
// ═══════════════════════════════════════════════════════════════

export const PROM_REGISTRY = Symbol('PROM_REGISTRY');

// ── Nombres de métricas — snake_case, prefijo signals_ ────────
// Prometheus convention: {namespace}_{subsystem}_{name}_{unit}

export const METRIC_NAMES = {
  // Eventos del event store
  EVENTS_TOTAL:         'signals_events_total',
  EVENTS_DLQ_TOTAL:     'signals_events_dlq_total',

  // Latencia de proyección (histogram)
  PROJECTION_DURATION:  'signals_projection_duration_seconds',

  // Snapshots (cache hit/miss)
  SNAPSHOT_HITS_TOTAL:  'signals_snapshot_hits_total',
  SNAPSHOT_MISSES_TOTAL:'signals_snapshot_misses_total',

  // Estado de señales
  ACTIVE_SIGNALS:       'signals_active_count',

  // HTTP API
  HTTP_DURATION:        'signals_http_request_duration_seconds',
  HTTP_REQUESTS_TOTAL:  'signals_http_requests_total',
} as const;

export type MetricName = typeof METRIC_NAMES[keyof typeof METRIC_NAMES];
