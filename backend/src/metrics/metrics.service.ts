// ═══════════════════════════════════════════════════════════════
// src/metrics/metrics.service.ts
//
// Servicio central de métricas Prometheus.
//
// DISEÑO:
//   - Un solo Registry compartido por toda la app.
//   - Todas las métricas se definen AQUÍ, una vez.
//   - Los otros servicios (DlqService, SnapshotService) solo llaman
//     métodos con nombres claros — nunca manipulan prom-client directamente.
//   - collectDefaultMetrics() activa métricas estándar de Node.js:
//     event loop lag, heap usado, GC, handles activos, etc.
//
// IMPORTANTE — Por qué NO usar un segundo proceso para /metrics:
//   El plan anterior creaba un segundo AppModule para servir métricas
//   en puerto 9090. Eso inicializa Firebase dos veces y duplica
//   conexiones. En este diseño /metrics vive en el mismo servidor,
//   protegido por IpAllowlistMiddleware (ver metrics.middleware.ts).
// ═══════════════════════════════════════════════════════════════

import {
  Injectable,
  Logger,
  OnModuleInit,
  OnModuleDestroy,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as prom from 'prom-client';
import { METRIC_NAMES } from './metrics.tokens';

// Tipos de label para type-safety en cada métrica
type EventLabels      = { type: string; status: 'success' | 'failed'; source: string };
type DlqLabels        = { type: string; error_code: string };
type ProjectionLabels = { signal_id: string };
type SnapshotLabels   = { signal_id: string };
type HttpLabels       = { method: string; route: string; status_code: string };

@Injectable()
export class MetricsService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(MetricsService.name);
  readonly registry: prom.Registry;
  private readonly enabled: boolean;

  // ── Contadores ─────────────────────────────────────────────

  private readonly eventsTotal: prom.Counter<string>;
  private readonly eventsDlqTotal: prom.Counter<string>;
  private readonly snapshotHitsTotal: prom.Counter<string>;
  private readonly snapshotMissesTotal: prom.Counter<string>;
  private readonly httpRequestsTotal: prom.Counter<string>;

  // ── Histogramas (latencia) ─────────────────────────────────

  private readonly projectionDuration: prom.Histogram<string>;
  private readonly httpDuration: prom.Histogram<string>;

  // ── Gauges (estado actual) ─────────────────────────────────

  private readonly activeSignals: prom.Gauge<string>;

  constructor(private readonly config: ConfigService) {
    this.enabled = this.config.get<boolean>('METRICS_ENABLED', true);

    // Registry propio — no usar el default global de prom-client.
    // Esto evita conflictos si en tests se instancia el servicio varias veces.
    this.registry = new prom.Registry();

    // Métricas default de Node.js: heap, event loop, GC, etc.
    if (this.enabled) {
      prom.collectDefaultMetrics({
        register: this.registry,
        prefix: 'nodejs_',
      });
    }

    // ── Definir todas las métricas ──────────────────────────

    this.eventsTotal = new prom.Counter({
      name: METRIC_NAMES.EVENTS_TOTAL,
      help: 'Total de eventos del event store procesados',
      labelNames: ['type', 'status', 'source'],
      registers: [this.registry],
    });

    this.eventsDlqTotal = new prom.Counter({
      name: METRIC_NAMES.EVENTS_DLQ_TOTAL,
      help: 'Total de eventos movidos al Dead Letter Queue',
      labelNames: ['type', 'error_code'],
      registers: [this.registry],
    });

    this.snapshotHitsTotal = new prom.Counter({
      name: METRIC_NAMES.SNAPSHOT_HITS_TOTAL,
      help: 'Número de veces que el cache de snapshots fue útil (hit)',
      labelNames: ['signal_id'],
      registers: [this.registry],
    });

    this.snapshotMissesTotal = new prom.Counter({
      name: METRIC_NAMES.SNAPSHOT_MISSES_TOTAL,
      help: 'Número de replays sin snapshot disponible (miss)',
      labelNames: ['signal_id'],
      registers: [this.registry],
    });

    this.httpRequestsTotal = new prom.Counter({
      name: METRIC_NAMES.HTTP_REQUESTS_TOTAL,
      help: 'Total de requests HTTP recibidos',
      labelNames: ['method', 'route', 'status_code'],
      registers: [this.registry],
    });

    // Buckets en segundos — calibrados para operaciones de proyección
    // que típicamente toman entre 50ms y 5s
    this.projectionDuration = new prom.Histogram({
      name: METRIC_NAMES.PROJECTION_DURATION,
      help: 'Tiempo de replay de proyección de señales (segundos)',
      labelNames: ['signal_id'],
      buckets: [0.05, 0.1, 0.25, 0.5, 1, 2, 5, 10],
      registers: [this.registry],
    });

    // Buckets para API HTTP — más granular en el rango rápido (< 500ms)
    this.httpDuration = new prom.Histogram({
      name: METRIC_NAMES.HTTP_DURATION,
      help: 'Latencia de requests HTTP (segundos)',
      labelNames: ['method', 'route', 'status_code'],
      buckets: [0.01, 0.05, 0.1, 0.25, 0.5, 1, 2],
      registers: [this.registry],
    });

    this.activeSignals = new prom.Gauge({
      name: METRIC_NAMES.ACTIVE_SIGNALS,
      help: 'Número actual de señales en estado active, in_profit o tp_hit_partial',
      registers: [this.registry],
    });
  }

  onModuleInit(): void {
    if (this.enabled) {
      this.logger.log(
        `Prometheus metrics enabled — ${Object.keys(METRIC_NAMES).length} metrics registered`,
      );
    } else {
      this.logger.warn('Metrics disabled via METRICS_ENABLED=false');
    }
  }

  onModuleDestroy(): void {
    // Limpiar el registry para evitar leaks en tests
    this.registry.clear();
  }

  // ── API pública ────────────────────────────────────────────
  // Métodos con nombres descriptivos — los otros servicios
  // no necesitan saber nada de prom-client.

  recordEvent(labels: EventLabels): void {
    if (!this.enabled) return;
    this.eventsTotal.inc(labels);
  }

  recordDlqMove(labels: DlqLabels): void {
    if (!this.enabled) return;
    this.eventsDlqTotal.inc(labels);
  }

  recordSnapshotHit(labels: SnapshotLabels): void {
    if (!this.enabled) return;
    this.snapshotHitsTotal.inc(labels);
  }

  recordSnapshotMiss(labels: SnapshotLabels): void {
    if (!this.enabled) return;
    this.snapshotMissesTotal.inc(labels);
  }

  recordHttpRequest(labels: HttpLabels): void {
    if (!this.enabled) return;
    this.httpRequestsTotal.inc(labels);
  }

  // Observar una duración de proyección — retorna una función
  // que al ser llamada registra el tiempo transcurrido.
  //
  // Uso:
  //   const done = this.metrics.startProjectionTimer({ signal_id: 'abc' });
  //   // ... lógica de proyección ...
  //   done(); // registra la duración
  startProjectionTimer(labels: ProjectionLabels): () => void {
    if (!this.enabled) return () => {};
    return this.projectionDuration.startTimer(labels);
  }

  // Igual que startProjectionTimer pero para HTTP requests
  startHttpTimer(labels: HttpLabels): () => void {
    if (!this.enabled) return () => {};
    return this.httpDuration.startTimer(labels);
  }

  setActiveSignals(count: number): void {
    if (!this.enabled) return;
    this.activeSignals.set(count);
  }

  // Exponer el texto en formato Prometheus para el endpoint /metrics
  async getMetricsText(): Promise<string> {
    return this.registry.metrics();
  }

  // Content-Type requerido por Prometheus scraper
  getContentType(): string {
    return this.registry.contentType;
  }
}
