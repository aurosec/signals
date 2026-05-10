// src/signals/events/dtos/event-payloads.dto.ts
//
// DTOs completos para TODOS los eventos del EventStore.
// Versión enterprise: validación estricta, market tipado, metadata de precisión.
// Reemplaza el archivo anterior completo.

import {
  IsString,
  IsEnum,
  IsNumber,
  IsBoolean,
  IsOptional,
  IsUrl,
  IsISO8601,
  Min,
  Max,
  Length,
  IsObject,
  ValidateNested,
  IsInt,
  IsPositive,
} from 'class-validator';
import { Type } from 'class-transformer';

// ════════════════════════════════════════════════════════════════
// ENUMS — Tipado estricto alineado con Flutter SignalMarket/Direction
// ════════════════════════════════════════════════════════════════

export enum MarketDto {
  CRYPTO      = 'crypto',
  FOREX       = 'forex',
  STOCKS      = 'stocks',
  INDICES     = 'indices',
  COMMODITIES = 'commodities',
}

export enum DirectionDto {
  LONG  = 'long',
  SHORT = 'short',
  BUY   = 'buy',   // alias para compatibilidad con admin panel Flutter
  SELL  = 'sell',  // alias
}

export enum TpLevelDto {
  TP1 = 'tp1',
  TP2 = 'tp2',
  TP3 = 'tp3',
}

export enum CloseReasonDto {
  MANUAL       = 'manual',
  EXPIRED      = 'expired',
  SL_HIT       = 'sl_hit',
  ADMIN_CANCEL = 'admin_cancelled',
}

export enum SlUpdateReasonDto {
  ROLLING_SL        = 'rolling_sl',
  RISK_MANAGEMENT   = 'risk_management',
  MANUAL            = 'manual',
  BREAK_EVEN        = 'break_even',
}

// ════════════════════════════════════════════════════════════════
// PRICE FORMATTING METADATA
// Permite al NotificationEngine formatear precios correctamente
// según el mercado y el símbolo.
// ════════════════════════════════════════════════════════════════

/**
 * Retorna la cantidad de decimales para formatear precios en notificaciones.
 * Alineado con Flutter _priceFormatter en signal_card.dart:
 *   > 1000 → 0 decimales (BTC, Stocks, Índices)
 *   > 1    → 4 decimales (ETH, Crypto mid-cap)
 *   rest   → 6 decimales (Crypto pequeños)
 * Forex siempre → 5 decimales
 */
export function getPriceDecimals(market: MarketDto | string, price: number): number {
  if (market === MarketDto.FOREX) return 5;
  if (market === MarketDto.COMMODITIES) return 2; // Gold, Oil → 2
  if (market === MarketDto.STOCKS) return 2;
  if (market === MarketDto.INDICES) return 1;     // SPX, NQ → 1
  // Crypto: dinámico por precio
  if (price > 1000) return 0;
  if (price > 1) return 4;
  return 6;
}

export function formatPrice(market: MarketDto | string, price: number): string {
  const decimals = getPriceDecimals(market, price);
  return price.toLocaleString('en-US', {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  });
}

// ════════════════════════════════════════════════════════════════
// SUB-DTOs REUTILIZABLES
// ════════════════════════════════════════════════════════════════

export class TakeProfitLevelDto {
  @IsNumber()
  @Min(0)
  price: number;

  @IsNumber()
  @Min(0)
  @Max(100)
  percent: number;
}

export class TakeProfitsDto {
  @IsOptional()
  @ValidateNested()
  @Type(() => TakeProfitLevelDto)
  tp1?: TakeProfitLevelDto;

  @IsOptional()
  @ValidateNested()
  @Type(() => TakeProfitLevelDto)
  tp2?: TakeProfitLevelDto;

  @IsOptional()
  @ValidateNested()
  @Type(() => TakeProfitLevelDto)
  tp3?: TakeProfitLevelDto;
}

export class StopLossDto {
  @IsNumber()
  @Min(0)
  price: number;

  @IsNumber()
  @Min(0)
  @Max(100)
  percent: number;
}

// ════════════════════════════════════════════════════════════════
// EVENTOS ORIGINALES (sin cambios — solo se agrega market tipado)
// ════════════════════════════════════════════════════════════════

export class SignalCreatedDto {
  @IsString()
  @Length(1, 20)
  symbol: string;

  @IsEnum(MarketDto)
  market: MarketDto;

  @IsEnum(DirectionDto)
  direction: DirectionDto;

  @IsNumber()
  @Min(0)
  entryPrice: number;

  @IsObject()
  @ValidateNested()
  @Type(() => TakeProfitsDto)
  takeProfits: TakeProfitsDto;

  @IsObject()
  @ValidateNested()
  @Type(() => StopLossDto)
  stopLoss: StopLossDto;

  // Para deep linking inmediato en la notificación de "nueva señal"
  @IsOptional()
  @IsBoolean()
  isVip?: boolean;
}

export class SignalActivatedDto {
  @IsISO8601()
  activatedAt: string;
}

export class TpUpdatedDto {
  @IsEnum(TpLevelDto)
  tpLevel: TpLevelDto;

  @IsNumber()
  @Min(0)
  newPrice: number;
}

export class TpHitDto {
  @IsEnum(TpLevelDto)
  tpLevel: TpLevelDto;

  @IsNumber()
  @Min(0)
  triggeredPrice: number;

  @IsISO8601()
  triggeredAt: string;
}

export class TpRollDto {
  @IsEnum(['tp1', 'tp2'])
  fromTP: string;

  @IsEnum(['tp2', 'tp3'])
  toTP: string;

  @IsNumber()
  @Min(0)
  newSL: number;

  @IsNumber()
  @Min(0)
  triggeredPrice: number;
}

export class SlMovedBeDto {
  @IsNumber()
  @Min(0)
  entryPrice: number;

  @IsNumber()
  @Min(0)
  newSL: number;

  @IsNumber()
  @Min(0)
  triggeredPrice: number;
}

export class SlHitDto {
  @IsNumber()
  @Min(0)
  triggeredPrice: number;

  @IsISO8601()
  triggeredAt: string;

  @IsNumber()
  pnl: number;
}

export class SignalCancelledDto {
  @IsString()
  @Length(5, 500)
  reason: string;
}

export class MediaAttachedDto {
  @IsUrl()
  imageUrl: string;

  @IsString()
  @Length(0, 280)
  caption: string;
}

export class NoteAddedDto {
  @IsString()
  @Length(1, 500)
  note: string;
}

// ════════════════════════════════════════════════════════════════
// NUEVOS DTOs — Edición total de señal activa
// ════════════════════════════════════════════════════════════════

/**
 * SL_MOVED_TO_BE — Admin mueve SL al precio de entrada (Break Even)
 * El backend calcula newSl = entryPrice — el admin solo confirma.
 */
export class SlMovedToBeDto {
  @IsBoolean()
  confirm: boolean; // true = el admin confirma la acción

  @IsBoolean()
  sendNotification: boolean;

  // Estos los calcula el controller consultando getSignalBasicData()
  // pero los incluimos para que el evento sea self-contained en el EventStore
  @IsOptional()
  @IsNumber()
  @Min(0)
  originalSl?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  newSl?: number;

  @IsOptional()
  @IsString()
  movedBy?: string; // uid del admin (lo inyecta el controller)

  @IsOptional()
  @IsString()
  pair?: string;

  @IsOptional()
  @IsEnum(MarketDto)
  market?: MarketDto;

  @IsOptional()
  @IsBoolean()
  isVip?: boolean;
}

/**
 * SL_UPDATED — Rolling SL o ajuste manual del Stop Loss
 */
export class SlUpdatedDto {
  @IsNumber()
  @IsPositive()
  newSl: number;

  @IsBoolean()
  sendNotification: boolean;

  @IsOptional()
  @IsEnum(SlUpdateReasonDto)
  reason?: SlUpdateReasonDto;

  // Inyectados por el controller:
  @IsOptional()
  @IsNumber()
  previousSl?: number;

  @IsOptional()
  @IsString()
  pair?: string;

  @IsOptional()
  @IsEnum(MarketDto)
  market?: MarketDto;

  @IsOptional()
  @IsBoolean()
  isVip?: boolean;

  @IsOptional()
  @IsString()
  updatedBy?: string;
}

/**
 * TP_PRICE_UPDATED — Mover precio de un TP específico
 */
export class TpPriceUpdatedDto {
  @IsInt()
  @Min(1)
  @Max(5)
  tpIndex: number; // 1, 2, 3...

  @IsNumber()
  @IsPositive()
  newPrice: number;

  @IsNumber()
  @Min(0)
  @Max(500)
  newPercentage: number; // % de ganancia respecto a entrada

  @IsBoolean()
  sendNotification: boolean;

  // Inyectados por el controller:
  @IsOptional()
  @IsNumber()
  previousPrice?: number;

  @IsOptional()
  @IsString()
  pair?: string;

  @IsOptional()
  @IsEnum(MarketDto)
  market?: MarketDto;

  @IsOptional()
  @IsBoolean()
  isVip?: boolean;

  @IsOptional()
  @IsString()
  updatedBy?: string;
}

/**
 * TP_ADDED — Agregar un TP nuevo cuando el mercado va mejor de lo esperado
 */
export class TpAddedDto {
  @IsNumber()
  @IsPositive()
  price: number;

  @IsNumber()
  @Min(0)
  @Max(500)
  percentage: number;

  @IsBoolean()
  sendNotification: boolean;

  // Inyectados por el controller:
  @IsOptional()
  @IsInt()
  tpIndex?: number; // Lo calcula el controller (takeProfits.length + 1)

  @IsOptional()
  @IsString()
  pair?: string;

  @IsOptional()
  @IsEnum(MarketDto)
  market?: MarketDto;

  @IsOptional()
  @IsBoolean()
  isVip?: boolean;

  @IsOptional()
  @IsString()
  addedBy?: string;
}

/**
 * TP_REMOVED — Eliminar el último TP para proteger ganancias
 */
export class TpRemovedDto {
  @IsInt()
  @Min(1)
  tpIndex: number;

  @IsOptional()
  @IsString()
  removedBy?: string;

  @IsOptional()
  @IsString()
  pair?: string;
}

/**
 * PARTIAL_CLOSE — Cerrar un % de la posición
 * Ejemplo: "salgan el 50% de la posición en TP1"
 */
export class PartialCloseDto {
  @IsNumber()
  @Min(1)
  @Max(99)
  percentage: number; // % de la posición (25, 50, 75)

  @IsNumber()
  @IsPositive()
  closePrice: number;

  @IsNumber()
  profitPercent: number; // % de ganancia en esta porción

  @IsBoolean()
  sendNotification: boolean;

  @IsOptional()
  @IsString()
  reason?: string;

  // Inyectados por el controller:
  @IsOptional()
  @IsString()
  pair?: string;

  @IsOptional()
  @IsEnum(MarketDto)
  market?: MarketDto;

  @IsOptional()
  @IsBoolean()
  isVip?: boolean;

  @IsOptional()
  @IsString()
  closedBy?: string;
}

/**
 * SIGNAL_UPDATED — Actualizar metadata de la señal (análisis, imagen, isVip)
 * Los campos de precio (entryPrice, SL, TPs) son INMUTABLES una vez creados.
 */
export class SignalUpdatedDto {
  @IsOptional()
  @IsString()
  @Length(0, 5000)
  analysis?: string;

  @IsOptional()
  @IsUrl()
  imageUrl?: string;

  @IsOptional()
  @IsBoolean()
  isVip?: boolean;

  @IsOptional()
  @IsString()
  updatedBy?: string;
}

/**
 * TARGET_COMPLETE — Todos los TPs alcanzados (lo emite el motor automático)
 */
export class TargetCompleteDto {
  @IsNumber()
  @IsPositive()
  finalPrice: number;

  @IsISO8601()
  completedAt: string;

  @IsOptional()
  @IsNumber()
  totalProfitPercent?: number;
}
