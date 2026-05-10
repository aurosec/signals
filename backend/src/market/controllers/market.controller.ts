// src/market/controllers/market.controller.ts
//
// Endpoints REST para el calendario económico y alertas contextuales.
// Separados en bloques públicos (autenticados) y admin (requiere rol admin).

import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Query,
  Param,
  Body,
  HttpCode,
  HttpStatus,
  Logger,
} from '@nestjs/common';

import { EventFeedService } from '../services/event-feed.service';
import { ContextEngine } from '../services/context.engine';
import { EconomicEvent, ImpactLevel, EventCategory } from '../types/market.types';

// ─── DTOs ─────────────────────────────────────────────────────────────────────

class DateRangeQuery {
  from?: string; // ISO date: "2026-05-07"
  to?: string;
}

class CurrencyQuery {
  days?: number;
}

class CreateEventDto {
  title: string;
  country: string;
  currency: string;
  impact: ImpactLevel;
  category: EventCategory;
  scheduledAt: string;     // ISO string
  forecast?: number | string;
  previous?: number | string;
  unit?: string;
  description?: string;
}

class UpdateEventDto {
  title?: string;
  country?: string;
  currency?: string;
  impact?: ImpactLevel;
  category?: EventCategory;
  scheduledAt?: string;
  forecast?: number | string;
  previous?: number | string;
  actual?: number | string;
  unit?: string;
  description?: string;
}

// ─── Controller ───────────────────────────────────────────────────────────────

// @UseGuards(FirebaseAuthGuard)  ← Descomenta cuando integres tu guard
@Controller('market')
export class MarketController {
  private readonly logger = new Logger(MarketController.name);

  constructor(
    private readonly eventFeed: EventFeedService,
    private readonly contextEngine: ContextEngine,
  ) {}

  // ══════════════════════════════════════════════════════════════
  // ENDPOINTS PÚBLICOS (autenticados)
  // ══════════════════════════════════════════════════════════════

  // ── GET /market/events/today ──────────────────────────────────
  @Get('events/today')
  async getTodayEvents() {
    const events = await this.eventFeed.getTodayEvents();
    return { success: true, count: events.length, data: events };
  }

  // ── GET /market/events/week ───────────────────────────────────
  @Get('events/week')
  async getWeekEvents() {
    const events = await this.eventFeed.getWeekEvents();
    return { success: true, count: events.length, data: events };
  }

  // ── GET /market/events/high-impact ────────────────────────────
  @Get('events/high-impact')
  async getHighImpactEvents(@Query('days') days?: string) {
    const d = days ? parseInt(days, 10) : 7;
    const events = await this.eventFeed.getHighImpactEvents(d);
    return { success: true, count: events.length, data: events };
  }

  // ── GET /market/events/currency/:code ─────────────────────────
  @Get('events/currency/:code')
  async getEventsForCurrency(
    @Param('code') code: string,
    @Query('days') days?: string,
  ) {
    const d = days ? parseInt(days, 10) : 3;
    const events = await this.eventFeed.getEventsForCurrency(code, d);
    return { success: true, count: events.length, data: events };
  }

  // ── GET /market/events?from=&to= ─────────────────────────────
  @Get('events')
  async getEvents(@Query() query: DateRangeQuery) {
    const from = query.from ? new Date(query.from) : new Date();
    const to = query.to
      ? new Date(query.to)
      : (() => { const d = new Date(); d.setDate(d.getDate() + 7); return d; })();

    const events = await this.eventFeed.getEvents(from, to);
    return { success: true, count: events.length, data: events };
  }

  // ══════════════════════════════════════════════════════════════
  // ALERTAS CONTEXTUALES
  // ══════════════════════════════════════════════════════════════

  // ── GET /market/context/alerts ────────────────────────────────
  // Retorna alertas para eventos de los próximos N minutos
  // vs todas las señales activas del usuario
  @Get('context/alerts')
  async getContextAlerts(@Query('minutes') minutes?: string) {
    const mins = minutes ? parseInt(minutes, 10) : 60;
    const events = await this.eventFeed.getUpcomingEvents(mins);
    const alerts = await this.contextEngine.analyze(events);
    return { success: true, count: alerts.length, data: alerts };
  }

  // ══════════════════════════════════════════════════════════════
  // ADMIN — CRUD de eventos manuales
  // ══════════════════════════════════════════════════════════════

  // ── POST /market/admin/events ─────────────────────────────────
  // @UseGuards(AdminGuard) ← Descomenta cuando integres tu guard
  @Post('admin/events')
  @HttpCode(HttpStatus.CREATED)
  async createEvent(@Body() dto: CreateEventDto) {
    const event = await this.eventFeed.createAdminEvent({
      title: dto.title,
      country: dto.country,
      currency: dto.currency,
      impact: dto.impact,
      category: dto.category,
      scheduledAt: new Date(dto.scheduledAt),
      forecast: dto.forecast,
      previous: dto.previous,
      unit: dto.unit,
      description: dto.description,
    });
    return { success: true, data: event };
  }

  // ── PUT /market/admin/events/:id ──────────────────────────────
  // @UseGuards(AdminGuard)
  @Put('admin/events/:id')
  @HttpCode(HttpStatus.OK)
  async updateEvent(
    @Param('id') id: string,
    @Body() dto: UpdateEventDto,
  ) {
    const updates: Partial<EconomicEvent> = { ...dto } as any;
    if (dto.scheduledAt) {
      updates.scheduledAt = new Date(dto.scheduledAt);
    }
    await this.eventFeed.updateAdminEvent(id, updates);
    return { success: true, message: `Event ${id} updated` };
  }

  // ── DELETE /market/admin/events/:id ───────────────────────────
  // @UseGuards(AdminGuard)
  @Delete('admin/events/:id')
  @HttpCode(HttpStatus.OK)
  async deleteEvent(@Param('id') id: string) {
    await this.eventFeed.deleteAdminEvent(id);
    return { success: true, message: `Event ${id} deleted` };
  }
}
