// src/signals/controllers/signals-admin.controller.ts
// endpoints de edición total de señal activa.

import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  NotFoundException,
  Param,
  Patch,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AdminGuard } from '../../admin/admin.guard';
import { Roles } from '../../admin/admin.decorator';
import { AdminRole } from '../../admin/admin.service';
import { EventStoreService } from '../events/event-store.service';
import { SignalEventType } from '../events/event.types';
import { AdminStatsService, AdminUsersService } from '../services/admin-services';
import { ulid } from 'ulid';
import {
  CreateSignalDto,
  UpdateSignalMetaDto,
  MoveSLToBeDto,
  UpdateSLDto,
  UpdateTpPriceDto,
  AddTpDto,
  PartialCloseDto,
  MarkTpHitDto,
  CloseSignalDto,
  UpdateUserTierDto,
} from '../dto/admin-signals.dto';

// ─── Controller ───────────────────────────────────────────────────────────────

@ApiTags('admin')
@ApiBearerAuth()
@UseGuards(AdminGuard)
@Roles(AdminRole.ADMIN)
@Controller('admin')
export class SignalsAdminController {
  constructor(
    private readonly eventStore: EventStoreService,
    private readonly stats: AdminStatsService,
    private readonly users: AdminUsersService,
  ) {}

  // ══════════════════════════════════════════════════════════════
  // SEÑALES — CRUD básico
  // ══════════════════════════════════════════════════════════════

  @Post('signals')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Crea una nueva señal de trading' })
  async createSignal(@Body() dto: CreateSignalDto, @Req() req: any) {
    const signalId = ulid();
    const slDiff = Math.abs(dto.entryPrice - dto.stopLoss);
    const rr = slDiff > 0 && dto.takeProfits.length > 0
      ? Math.abs(dto.takeProfits[0].price - dto.entryPrice) / slDiff
      : 0;

    await this.eventStore.append({
      signalId,
      type: SignalEventType.SIGNAL_CREATED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        ...dto,
        riskRewardRatio: Math.round(rr * 100) / 100,
        createdBy: req.user.uid,
        status: 'pending',
      },
    });

    return { signalId, status: 'pending' };
  }

  @Patch('signals/:id/meta')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Actualiza metadatos de una señal (análisis, imagen, VIP)' })
  async updateSignalMeta(
    @Param('id') id: string,
    @Body() dto: UpdateSignalMetaDto,
    @Req() req: any,
  ) {
    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.SIGNAL_UPDATED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: { ...dto, updatedBy: req.user.uid },
    }, dto.expectedVersion);
    return { updated: true };
  }

  @Post('signals/:id/activate')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Activa una señal pendiente' })
  async activateSignal(@Param('id') id: string, @Req() req: any) {
    // Necesitamos el par y mercado para la notificación
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.SIGNAL_ACTIVATED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        activatedBy: req.user.uid,
        activatedAt: new Date().toISOString(),
        pair: signal.pair,
        market: signal.market,
      },
    });
    return { status: 'active' };
  }

  @Delete('signals/:id')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Cancela/Elimina una señal' })
  async cancelSignal(@Param('id') id: string, @Req() req: any) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.SIGNAL_CANCELLED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        reason: 'admin_cancelled',
        cancelledBy: req.user.uid,
        pair: signal.pair,
      },
    });
    return { cancelled: true };
  }

  @Post('signals/:id/close')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Cierra una señal manualmente o por SL/TP' })
  async closeSignal(
    @Param('id') id: string,
    @Body() dto: CloseSignalDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.SIGNAL_CANCELLED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        reason: dto.reason,
        closedAtPrice: dto.closedAtPrice,
        result: dto.result,
        closedBy: req.user.uid,
        pair: signal.pair,
      },
    }, dto.expectedVersion);
    return { status: 'closed' };
  }

  // ══════════════════════════════════════════════════════════════
  // SEÑALES — EDICIÓN TOTAL (operaciones de trading)
  // ══════════════════════════════════════════════════════════════

  /** Mueve SL a Break Even (newSl = entryPrice). */
  @Post('signals/:id/sl/move-to-be')
  @HttpCode(HttpStatus.OK)
  async moveSLToBreakEven(
    @Param('id') id: string,
    @Body() dto: MoveSLToBeDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.SL_MOVED_TO_BE,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        originalSl: signal.stopLoss,
        newSl: signal.entryPrice,
        entryPrice: signal.entryPrice,
        pair: signal.pair,
        market: signal.market,
        isVip: signal.isVip,
        sendNotification: dto.sendNotification,
        movedBy: req.user.uid,
      },
    }, dto.expectedVersion);

    return { newSl: signal.entryPrice, type: 'break_even' };
  }

  /** Rolling SL o cualquier ajuste manual del Stop Loss. */
  @Patch('signals/:id/sl')
  @HttpCode(HttpStatus.OK)
  async updateStopLoss(
    @Param('id') id: string,
    @Body() dto: UpdateSLDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.SL_UPDATED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        previousSl: signal.stopLoss,
        newSl: dto.newSl,
        pair: signal.pair,
        market: signal.market,
        isVip: signal.isVip,
        sendNotification: dto.sendNotification,
        updatedBy: req.user.uid,
        reason: dto.reason ?? 'manual',
      },
    }, dto.expectedVersion);

    return { previousSl: signal.stopLoss, newSl: dto.newSl };
  }

  /** Mueve el precio de un TP específico. */
  @Patch('signals/:id/tp/:tpIndex')
  @HttpCode(HttpStatus.OK)
  async updateTpPrice(
    @Param('id') id: string,
    @Param('tpIndex') tpIndex: string,
    @Body() dto: UpdateTpPriceDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);
    const tp = signal.takeProfits?.find((t: any) => t.index === +tpIndex);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.TP_PRICE_UPDATED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        tpIndex: +tpIndex,
        previousPrice: tp?.price ?? 0,
        newPrice: dto.newPrice,
        newPercentage: dto.newPercentage,
        pair: signal.pair,
        market: signal.market,
        isVip: signal.isVip,
        sendNotification: dto.sendNotification,
        updatedBy: req.user.uid,
      },
    }, dto.expectedVersion);

    return { tpIndex: +tpIndex, newPrice: dto.newPrice };
  }

  /** Agrega un TP nuevo (el mercado va mejor de lo esperado). */
  @Post('signals/:id/tp')
  @HttpCode(HttpStatus.CREATED)
  async addTakeProfit(
    @Param('id') id: string,
    @Body() dto: AddTpDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);
    const nextTpIndex = (signal.takeProfits?.length ?? 0) + 1;

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.TP_ADDED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        tpIndex: nextTpIndex,
        price: dto.price,
        percentage: dto.percentage,
        pair: signal.pair,
        market: signal.market,
        isVip: signal.isVip,
        sendNotification: dto.sendNotification,
        addedBy: req.user.uid,
      },
    }, dto.expectedVersion);

    return { tpIndex: nextTpIndex, price: dto.price };
  }

  /** Elimina el último TP (para proteger ganancias). */
  @Delete('signals/:id/tp/:tpIndex')
  @HttpCode(HttpStatus.OK)
  async removeTakeProfit(
    @Param('id') id: string,
    @Param('tpIndex') tpIndex: string,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.TP_REMOVED,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        tpIndex: +tpIndex,
        removedBy: req.user.uid,
        pair: signal.pair,
      },
    });

    return { removed: true, tpIndex: +tpIndex };
  }

  /** Cierra parcialmente la posición. */
  @Post('signals/:id/partial-close')
  @HttpCode(HttpStatus.OK)
  async partialClose(
    @Param('id') id: string,
    @Body() dto: PartialCloseDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.PARTIAL_CLOSE,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        percentage: dto.percentage,
        closePrice: dto.closePrice,
        profitPercent: dto.profitPercent,
        pair: signal.pair,
        market: signal.market,
        isVip: signal.isVip,
        sendNotification: dto.sendNotification,
        closedBy: req.user.uid,
        reason: dto.reason,
      },
    }, dto.expectedVersion);

    return { percentage: dto.percentage, profitPercent: dto.profitPercent };
  }

  /** Marca un TP como alcanzado manualmente. */
  @Post('signals/:id/tp-hit')
  @HttpCode(HttpStatus.OK)
  async markTpHit(
    @Param('id') id: string,
    @Body() dto: MarkTpHitDto,
    @Req() req: any,
  ) {
    const signal: any = await this.stats.getSignalBasicData(id);
    if (!signal) throw new NotFoundException(`Signal ${id} not found`);

    await this.eventStore.append({
      signalId: id,
      type: SignalEventType.TP_HIT,
      source: 'admin_panel',
      createdBy: req.user.uid,
      data: {
        tpIndex: dto.tpIndex,
        tpPrice: dto.hitPrice,
        profitPercent: dto.profitPercent,
        pair: signal.pair,
        market: signal.market,
        isVip: signal.isVip,
        markedBy: req.user.uid,
        hitAt: new Date().toISOString(),
      },
    });

    return { tpIndex: dto.tpIndex, status: 'hit' };
  }

  // ══════════════════════════════════════════════════════════════
  // STATS Y LISTAS
  // ══════════════════════════════════════════════════════════════

  @Get('signals')
  async listSignals(
    @Query('status') status?: string,
    @Query('market') market?: string,
    @Query('limit') limit = 30,
    @Query('page') page = 1,
  ) {
    return this.stats.listSignals({ status, market, limit: +limit, page: +page });
  }

  @Get('signals/stats')
  async getDashboardStats() {
    return this.stats.getDashboardStats();
  }

  @Get('signals/:id/events')
  async getSignalEvents(@Param('id') id: string) {
    return this.stats.getSignalEventHistory(id);
  }

  // ══════════════════════════════════════════════════════════════
  // USUARIOS
  // ══════════════════════════════════════════════════════════════

  @Get('users')
  async listUsers(
    @Query('tier') tier?: 'free' | 'vip',
    @Query('limit') limit = 50,
    @Query('search') search?: string,
  ) {
    return this.users.listUsers({ tier, limit: +limit, search });
  }

  @Patch('users/:uid/tier')
  @Roles(AdminRole.SUPERADMIN)
  @HttpCode(HttpStatus.OK)
  async updateUserTier(
    @Param('uid') uid: string,
    @Body() dto: UpdateUserTierDto,
  ) {
    return this.users.updateUserTier(uid, dto.tier, dto.expiresAt);
  }
}