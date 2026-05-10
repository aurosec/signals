// ═══════════════════════════════════════════════════════════════
// src/signals/dlq/dlq.controller.ts
//
// Endpoints REST para el Admin Panel.
// Todos protegidos con AdminGuard — solo admins pueden ver el DLQ.
//
// Endpoints:
//   GET  /dlq/summary                    → resumen agregado
//   GET  /dlq/:signalId                  → DLQ de una señal
//   GET  /dlq/:signalId/:eventId         → registro específico
//   POST /dlq/:signalId/:eventId/retry   → reintentar manualmente
//   POST /dlq/:signalId/:eventId/force-retry → forzar (skip backoff)
// ═══════════════════════════════════════════════════════════════

import {
  Controller,
  Get,
  Post,
  Param,
  Query,
  UseGuards,
  Logger,
  NotFoundException,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { DlqService } from './dlq.service';
import { DlqStatus } from './dlq.types';

// Importa tu AdminGuard existente del módulo de admin
// Ajusta el path según la estructura de tu proyecto
import { AdminGuard } from '../../admin/admin.guard';

@Controller('dlq')
@UseGuards(AdminGuard)
export class DlqController {
  private readonly logger = new Logger(DlqController.name);

  constructor(private readonly dlqService: DlqService) {}

  // ── GET /dlq/summary ──────────────────────────────────────────
  // Resumen global: total de eventos, agrupados por status.
  // Útil para el dashboard del Admin Panel.
  @Get('summary')
  async summary() {
    return this.dlqService.getSummary();
  }

  // ── GET /dlq/:signalId ────────────────────────────────────────
  // Lista todos los eventos en DLQ para una señal específica.
  // Opcional: filtrar por status con ?status=pending
  @Get(':signalId')
  async listBySignal(
    @Param('signalId') signalId: string,
    @Query('status') status?: string,
    @Query('limit') limit?: string,
  ) {
    const validStatuses: DlqStatus[] = ['pending', 'retrying', 'resolved', 'exhausted'];
    const parsedStatus =
      status && validStatuses.includes(status as DlqStatus)
        ? (status as DlqStatus)
        : undefined;

    return this.dlqService.listBySignal(
      signalId,
      parsedStatus,
      limit ? parseInt(limit, 10) : 50,
    );
  }

  // ── GET /dlq/:signalId/:eventId ───────────────────────────────
  // Detalle de un registro DLQ específico.
  @Get(':signalId/:eventId')
  async getRecord(
    @Param('signalId') signalId: string,
    @Param('eventId') eventId: string,
  ) {
    const record = await this.dlqService.getRecord(signalId, eventId);

    if (!record) {
      throw new NotFoundException(
        `DLQ record not found: signalId=${signalId} eventId=${eventId}`,
      );
    }

    return record;
  }

  // ── POST /dlq/:signalId/:eventId/retry ────────────────────────
  // Reintenta un evento respetando el backoff configurado.
  // Falla si nextRetryAt está en el futuro — usar /force-retry para saltarlo.
  @Post(':signalId/:eventId/retry')
  @HttpCode(HttpStatus.OK)
  async retry(
    @Param('signalId') signalId: string,
    @Param('eventId') eventId: string,
  ) {
    this.logger.log(`Manual retry requested: signalId=${signalId} eventId=${eventId}`);
    return this.dlqService.retryEvent(signalId, eventId, false);
  }

  // ── POST /dlq/:signalId/:eventId/force-retry ──────────────────
  // Fuerza el reintento ignorando backoff y status 'exhausted'.
  // Útil para intervención manual del admin.
  @Post(':signalId/:eventId/force-retry')
  @HttpCode(HttpStatus.OK)
  async forceRetry(
    @Param('signalId') signalId: string,
    @Param('eventId') eventId: string,
  ) {
    this.logger.warn(`Force retry: signalId=${signalId} eventId=${eventId}`);
    return this.dlqService.retryEvent(signalId, eventId, true);
  }
}
