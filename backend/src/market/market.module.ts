// src/market/market.module.ts
//
// Módulo raíz del sistema de calendario económico.
// Registra todos los providers, importa las dependencias necesarias
// y exporta los servicios que AppModule y otros módulos necesitan.
//
// Dependencias externas que reutiliza (ya existen en el proyecto):
//   - HttpModule (axios) → para llamadas a APIs externas
//   - ScheduleModule → para @Cron (ya registrado en AppModule)
//   - ConfigModule → para API keys desde .env
//   - RedisModule → @Global, ya inyecta REDIS_CLIENT automáticamente
//
// NO crea una instancia nueva de Redis — reutiliza la global de RedisModule.

import { Module } from '@nestjs/common';
import { HttpModule } from '@nestjs/axios';
import { ConfigModule, ConfigService } from '@nestjs/config';

// ── Providers del módulo ──────────────────────────────────────────────────────
import {
  TradingEconomicsProvider,
  FinnhubProvider,
  AdminEventProvider,
  EventFeedFactory,
} from './providers/event-feed.provider';
import { EventFeedService } from './services/event-feed.service';
import { ContextEngine } from './services/context.engine';
import { MarketAlertScheduler } from './services/market-alert.scheduler';

// ── Controller ────────────────────────────────────────────────────────────────
import { MarketController } from './controllers/market.controller';

@Module({
  imports: [
    ConfigModule,
    // HttpModule con timeout razonable para APIs de calendario económico
    HttpModule.registerAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        timeout: config.get<number>('HTTP_TIMEOUT_MS', 10_000),
        maxRedirects: 3,
      }),
    }),
    // RedisModule es @Global — REDIS_CLIENT ya está disponible sin importar
    // NotificationsModule no se necesita aquí porque MarketAlertScheduler
    // envía directamente vía firebase-admin/messaging (no pasa por BullMQ)
  ],

  controllers: [MarketController],

  providers: [
    // ── API Keys inyectadas desde ConfigService ───────────────────────────
    {
      provide: 'TRADING_ECONOMICS_API_KEY',
      inject: [ConfigService],
      useFactory: (config: ConfigService) =>
        config.get<string>('TRADING_ECONOMICS_API_KEY', 'demo'),
    },
    {
      provide: 'FINNHUB_API_KEY',
      inject: [ConfigService],
      useFactory: (config: ConfigService) =>
        config.get<string>('FINNHUB_API_KEY', ''),
    },

    // ── Proveedores de datos ──────────────────────────────────────────────
    TradingEconomicsProvider,
    FinnhubProvider,
    AdminEventProvider,
    EventFeedFactory,

    // ── Servicios principales ─────────────────────────────────────────────
    // EventFeedService inyecta REDIS_CLIENT via @Inject(REDIS_CLIENT)
    // que RedisModule (@Global) ya provee automáticamente
    EventFeedService,
    ContextEngine,

    // ── Scheduler — el cron que genera alertas contextuales ───────────────
    MarketAlertScheduler,
  ],

  // Exportar para que otros módulos puedan leer eventos y alertas
  exports: [EventFeedService, ContextEngine],
})
export class MarketModule {}

// ════════════════════════════════════════════════════════════════════════════
// VARIABLES DE ENTORNO REQUERIDAS (.env)
// ════════════════════════════════════════════════════════════════════════════
//
// # Proveedor principal (trading_economics | finnhub)
// TRADING_ECONOMICS_API_KEY=tu_key_aqui
// FINNHUB_API_KEY=tu_key_aqui
//
// # El proveedor activo se controla desde Firestore (sin redeploy):
// # app_config/market_settings → { primaryEventProvider: "trading_economics" }
//
// # Redis (ya configurado en RedisModule)
// REDIS_URL=redis://localhost:6379
