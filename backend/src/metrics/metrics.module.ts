// ═══════════════════════════════════════════════════════════════
// src/metrics/metrics.module.ts
//
// Módulo de métricas.
//
// PATRÓN IMPORTANTE — MiddlewareConsumer:
//   IpAllowlistMiddleware se aplica SOLO a /metrics.
//   No queremos que el middleware de IP bloquee otros endpoints.
//   NestJS permite esto con MiddlewareConsumer.apply().forRoutes().
//
// MetricsService se exporta para que DlqService y SnapshotService
// puedan inyectarlo sin importar MetricsModule completo.
// ═══════════════════════════════════════════════════════════════

import {
  Module,
  NestModule,
  MiddlewareConsumer,
  RequestMethod,
  Global,
} from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { MetricsService } from './metrics.service';
import { MetricsController } from './metrics.controller';
import { MetricsInterceptor } from './interceptors/metrics.interceptor';
import { IpAllowlistMiddleware } from './middleware/ip-allowlist.middleware';

@Global() // MetricsService disponible en toda la app sin importar el módulo
@Module({
  imports: [ConfigModule],
  controllers: [MetricsController],
  providers: [
    MetricsService,
    MetricsInterceptor,
    IpAllowlistMiddleware,
  ],
  exports: [MetricsService, MetricsInterceptor],
})
export class MetricsModule implements NestModule {
  configure(consumer: MiddlewareConsumer): void {
    // IpAllowlist SOLO para el endpoint de métricas
    // Todos los demás endpoints funcionan normalmente
    consumer
      .apply(IpAllowlistMiddleware)
      .forRoutes({ path: 'metrics', method: RequestMethod.GET });
  }
}
