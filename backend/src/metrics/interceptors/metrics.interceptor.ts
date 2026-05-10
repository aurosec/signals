// ═══════════════════════════════════════════════════════════════
// src/metrics/interceptors/metrics.interceptor.ts
//
// Interceptor global que mide la latencia de todos los endpoints.
//
// Se aplica en AppModule como APP_INTERCEPTOR — un solo lugar,
// cubre toda la API automáticamente.
//
// Normalización de rutas:
//   /signals/abc-123/events → /signals/:id/events
//   Sin normalizar, cada ID único crea una serie de métricas
//   separada y Prometheus explota con cardinalidad alta.
// ═══════════════════════════════════════════════════════════════

import {
  Injectable,
  NestInterceptor,
  ExecutionContext,
  CallHandler,
  Logger,
} from '@nestjs/common';
import { Observable } from 'rxjs';
import { tap, catchError } from 'rxjs/operators';
import { throwError } from 'rxjs';
import { Request, Response } from 'express';
import { MetricsService } from '../metrics.service';

// Rutas a excluir de las métricas HTTP para no contaminar los datos
// con checks de salud que se ejecutan cada 30s
const EXCLUDED_ROUTES = new Set(['/health', '/health/live', '/health/ready', '/metrics']);

@Injectable()
export class MetricsInterceptor implements NestInterceptor {
  private readonly logger = new Logger(MetricsInterceptor.name);

  constructor(private readonly metrics: MetricsService) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    // Solo medir HTTP (no WS, no RPC)
    if (context.getType() !== 'http') {
      return next.handle();
    }

    const req = context.switchToHttp().getRequest<Request>();
    const { method, path } = req;

    // Excluir rutas de health y metrics
    if (EXCLUDED_ROUTES.has(path)) {
      return next.handle();
    }

    const normalizedRoute = this.normalizeRoute(path);

    // startTimer() retorna una función que al llamarse registra la duración
    // La llamamos en tap() (éxito) y catchError() (fallo)
    const stopTimer = this.metrics.startHttpTimer({
      method,
      route: normalizedRoute,
      status_code: '0', // placeholder — se sobreescribe abajo
    });

    const res = context.switchToHttp().getResponse<Response>();

    return next.handle().pipe(
      tap(() => {
        const statusCode = String(res.statusCode || 200);
        this.metrics.recordHttpRequest({
          method,
          route: normalizedRoute,
          status_code: statusCode,
        });
        // Reconstruir el timer con el status code real
        this.metrics.startHttpTimer({
          method,
          route: normalizedRoute,
          status_code: statusCode,
        })();
      }),
      catchError((error) => {
        const statusCode = String(error.status || 500);
        this.metrics.recordHttpRequest({
          method,
          route: normalizedRoute,
          status_code: statusCode,
        });
        this.metrics.startHttpTimer({
          method,
          route: normalizedRoute,
          status_code: statusCode,
        })();
        return throwError(() => error);
      }),
    );
  }

  // ── Normalización de rutas ─────────────────────────────────
  // Convierte paths con IDs dinámicos a templates estáticos.
  // Esto evita alta cardinalidad en Prometheus.
  //
  // /signals/abc-123           → /signals/:id
  // /signals/abc-123/events    → /signals/:id/events
  // /dlq/sig-001/evt-002/retry → /dlq/:signalId/:eventId/retry
  // /users/uid-xyz             → /users/:id
  private normalizeRoute(path: string): string {
    return (
      path
        // UUIDs (xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx)
        .replace(
          /[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/gi,
          ':uuid',
        )
        // Firebase UIDs (28 chars alfanuméricos)
        .replace(/\/[A-Za-z0-9]{20,28}(\/|$)/g, '/:id$1')
        // IDs tipo "sig-abc123" o "evt-xyz456"
        .replace(/\/(sig|evt|usr|ord)-[A-Za-z0-9]+/g, '/:id')
        // Números puros en path segments
        .replace(/\/\d+/g, '/:n')
    );
  }
}
