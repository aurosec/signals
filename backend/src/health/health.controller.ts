// ═══════════════════════════════════════════════════════════════
// src/health/health.controller.ts
//
// Tres endpoints públicos (sin autenticación) para distintos consumidores:
//
//   GET /health       → UptimeRobot, dashboards, monitoreo externo
//   GET /health/live  → Kubernetes liveness probe (proceso vivo?)
//   GET /health/ready → Kubernetes readiness probe (listo para tráfico?)
//
// IMPORTANTE: estos endpoints DEBEN ser públicos.
// Si usas AdminGuard global, excluir estas rutas explícitamente.
// ═══════════════════════════════════════════════════════════════

import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Logger,
  Res,
} from '@nestjs/common';
import { HealthCheckResult } from '@nestjs/terminus';
import { HealthService } from './health.service';
import { Response } from 'express';
import { LivenessResponse, ReadinessResponse } from './health.types';

@Controller('health')
export class HealthController {
  private readonly logger = new Logger(HealthController.name);

  constructor(private readonly healthService: HealthService) {}

  // ── GET /health ────────────────────────────────────────────
  // Respuesta completa del estado de todos los servicios.
  // 200 → todo bien.
  // 503 → al menos un servicio crítico está caído.
  //
  // Terminus maneja automáticamente el código HTTP según el resultado.
  @Get()
  @HttpCode(HttpStatus.OK)
  async health(): Promise<HealthCheckResult> {
    // HealthCheckError de terminus se propaga como excepción HTTP
    // — NestJS la captura y retorna 503 automáticamente.
    return this.healthService.check();
  }

  // ── GET /health/live ───────────────────────────────────────
  // Solo verifica que el proceso Node.js está vivo.
  // No verifica Firebase — intencionalmente ligero.
  // Si este endpoint falla → Kubernetes reinicia el pod.
  @Get('live')
  @HttpCode(HttpStatus.OK)
  liveness(): LivenessResponse {
    const memoryMb = Math.round(process.memoryUsage().heapUsed / 1_024 / 1_024);

    return {
      status: 'alive',
      uptime_seconds: Math.floor(process.uptime()),
      timestamp: new Date().toISOString(),
      memory_mb: memoryMb,
    };
  }

  // ── GET /health/ready ──────────────────────────────────────
  // Verifica si el servicio puede procesar requests.
  // Más estricto que /live pero no lanza excepción en fallo
  // — retorna 200 siempre para que Kubernetes lea el body.
  //
  // Si prefieres 503 en not_ready, cambia @HttpCode a dinámico
  // con @Res() y res.status(...).json(...)
  @Get('ready')
  @HttpCode(HttpStatus.OK)
  async readiness(): Promise<ReadinessResponse> {
    const result = await this.healthService.readiness();

    if (result.status === 'not_ready') {
      this.logger.warn('Readiness check failed', { reason: result.reason });
    }

    return {
      ...result,
      timestamp: new Date().toISOString(),
    };
  }
}
