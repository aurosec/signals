// ═══════════════════════════════════════════════════════════════
// src/metrics/metrics.controller.ts
//
// Endpoint GET /metrics — para Prometheus scraper.
//
// Protegido por IpAllowlistMiddleware aplicado en MetricsModule.
// No usa AdminGuard — Prometheus no tiene token de Firebase.
//
// El Content-Type es crítico: si no es text/plain; version=0.0.4
// Prometheus no puede parsear la respuesta.
// ═══════════════════════════════════════════════════════════════

import { Controller, Get, Res } from '@nestjs/common';
import { Response } from 'express';
import { MetricsService } from './metrics.service';

@Controller('metrics')
export class MetricsController {
  constructor(private readonly metricsService: MetricsService) {}

  @Get()
  async getMetrics(@Res() res: Response): Promise<void> {
    // Content-Type específico de Prometheus — no usar application/json
    res.set('Content-Type', this.metricsService.getContentType());
    const metricsText = await this.metricsService.getMetricsText();
    res.end(metricsText);
  }
}
