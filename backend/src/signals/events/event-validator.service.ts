// src/signals/events/event-validator.service.ts
//
// Versión completa — registra todos los eventos incluidos los nuevos.
// Reemplaza el archivo anterior.

import { Injectable, BadRequestException, Logger } from '@nestjs/common';
import { SignalEventType } from './event.types';
import { plainToInstance } from 'class-transformer';
import { validateSync } from 'class-validator';

import {
  SignalCreatedDto,
  SignalActivatedDto,
  TpUpdatedDto,
  TpHitDto,
  TpRollDto,
  SlMovedBeDto,
  SlHitDto,
  SignalCancelledDto,
  MediaAttachedDto,
  NoteAddedDto,
  TargetCompleteDto,
  // ── Nuevos ────────────────────────────────────────
  SlMovedToBeDto,
  SlUpdatedDto,
  TpPriceUpdatedDto,
  TpAddedDto,
  TpRemovedDto,
  PartialCloseDto,
  DirectionDto,
  MarketDto,
  SignalUpdatedDto,
} from './dtos/event-payloads.dto';

@Injectable()
export class EventValidatorService {
  private readonly logger = new Logger(EventValidatorService.name);

  // ── Mapa de tipo de evento → DTO de validación ─────────────────────────────
  private readonly dtoMap: Partial<Record<SignalEventType, any>> = {
    // Eventos originales
    [SignalEventType.SIGNAL_CREATED]:    SignalCreatedDto,
    [SignalEventType.SIGNAL_ACTIVATED]:  SignalActivatedDto,
    [SignalEventType.TP_UPDATED]:        TpUpdatedDto,
    [SignalEventType.TP_HIT]:            TpHitDto,
    [SignalEventType.TP_ROLL]:           TpRollDto,
    [SignalEventType.SL_MOVED_BE]:       SlMovedBeDto,
    [SignalEventType.SL_HIT]:            SlHitDto,
    [SignalEventType.SIGNAL_CANCELLED]:  SignalCancelledDto,
    [SignalEventType.MEDIA_ATTACHED]:    MediaAttachedDto,
    [SignalEventType.NOTE_ADDED]:        NoteAddedDto,
    [SignalEventType.TARGET_COMPLETE]:   TargetCompleteDto,

    // Eventos de edición total de señal activa
    [SignalEventType.SL_MOVED_TO_BE]:   SlMovedToBeDto,
    [SignalEventType.SL_UPDATED]:       SlUpdatedDto,
    [SignalEventType.TP_PRICE_UPDATED]: TpPriceUpdatedDto,
    [SignalEventType.TP_ADDED]:         TpAddedDto,
    [SignalEventType.TP_REMOVED]:       TpRemovedDto,
    [SignalEventType.PARTIAL_CLOSE]:    PartialCloseDto,
    [SignalEventType.SIGNAL_UPDATED]:   SignalUpdatedDto,
  };

  validate(type: SignalEventType, data: Record<string, any>): void {
    const DtoClass = this.dtoMap[type];

    if (!DtoClass) {
      // En producción: fallo explícito. No dejamos eventos sin esquema.
      throw new BadRequestException(
        `No validator registered for event type: ${type}. ` +
        `Add the DTO to EventValidatorService.dtoMap.`
      );
    }

    const instance = plainToInstance(DtoClass, data);
    const errors = validateSync(instance as object, {
      whitelist: true,
      forbidNonWhitelisted: false, // Los campos extra (inyectados por controller) se ignoran
      skipMissingProperties: true, // Los @IsOptional son realmente opcionales
    });

    if (errors.length > 0) {
      const messages = errors
          .map((err) => {
            const constraints = Object.values(err.constraints || {}).join(', ');
            return `${err.property}: ${constraints}`;
          })
          .join('; ');

      this.logger.warn(`Validation failed for ${type}`, { errors: messages, data });
      throw new BadRequestException(`Invalid payload for ${type}: ${messages}`);
    }

    this.logger.debug(`Event ${type} validated successfully`);

    // ── Validaciones de Lógica de Negocio ────────────────────────────────────
    this.validateBusinessRules(type, instance);
  }

  private validateBusinessRules(type: SignalEventType, data: any): void {
    switch (type) {
      case SignalEventType.SIGNAL_CREATED:
        this.validateSignalCreation(data as SignalCreatedDto);
        break;
      case SignalEventType.SL_UPDATED:
        this.validateSlUpdate(data as SlUpdatedDto);
        break;
      case SignalEventType.TP_PRICE_UPDATED:
        this.validateTpUpdate(data as TpPriceUpdatedDto);
        break;
      // Añadir más casos según sea necesario
    }
  }

  private validateSignalCreation(dto: SignalCreatedDto): void {
    const isLong = dto.direction === DirectionDto.LONG || dto.direction === DirectionDto.BUY;
    const entry = dto.entryPrice;
    const sl = dto.stopLoss.price;

    if (isLong) {
      if (sl >= entry) {
        throw new BadRequestException(`Invalid Long: StopLoss (${sl}) must be below Entry (${entry})`);
      }
      if (dto.takeProfits.tp1 && dto.takeProfits.tp1.price <= entry) {
        throw new BadRequestException(`Invalid Long: TP1 (${dto.takeProfits.tp1.price}) must be above Entry (${entry})`);
      }
      // Jerarquía de TPs
      const tp1 = dto.takeProfits.tp1?.price;
      const tp2 = dto.takeProfits.tp2?.price;
      const tp3 = dto.takeProfits.tp3?.price;
      if (tp1 && tp2 && tp2 <= tp1) throw new BadRequestException('TP2 must be above TP1');
      if (tp2 && tp3 && tp3 <= tp2) throw new BadRequestException('TP3 must be above TP2');

    } else {
      // Short
      if (sl <= entry) {
        throw new BadRequestException(`Invalid Short: StopLoss (${sl}) must be above Entry (${entry})`);
      }
      if (dto.takeProfits.tp1 && dto.takeProfits.tp1.price >= entry) {
        throw new BadRequestException(`Invalid Short: TP1 (${dto.takeProfits.tp1.price}) must be below Entry (${entry})`);
      }
      // Jerarquía de TPs
      const tp1 = dto.takeProfits.tp1?.price;
      const tp2 = dto.takeProfits.tp2?.price;
      const tp3 = dto.takeProfits.tp3?.price;
      if (tp1 && tp2 && tp2 >= tp1) throw new BadRequestException('TP2 must be below TP1');
      if (tp2 && tp3 && tp3 >= tp2) throw new BadRequestException('TP3 must be below TP2');
    }
  }

  private validateSlUpdate(dto: SlUpdatedDto): void {
    const isLong = dto.direction === DirectionDto.LONG || dto.direction === DirectionDto.BUY;
    const entry = dto.entryPrice;
    const newSl = dto.newSl;

    if (isLong) {
      if (newSl >= (dto.currentPrice || entry)) {
        // En un Long, el SL debe estar siempre por debajo del precio de mercado/entrada.
        throw new BadRequestException(`[Error de Trading] En una COMPRA (Long), el Stop Loss (${newSl}) debe estar por debajo del precio de entrada o mercado (${dto.currentPrice || entry}).`);
      }
    } else {
      if (newSl <= (dto.currentPrice || entry)) {
        // En un Short, el SL debe estar siempre por encima.
        throw new BadRequestException(`[Error de Trading] En una VENTA (Short), el Stop Loss (${newSl}) debe estar por encima del precio de entrada o mercado (${dto.currentPrice || entry}).`);
      }
    }
  }

  private validateTpUpdate(dto: TpPriceUpdatedDto): void {
    const isLong = dto.direction === DirectionDto.LONG || dto.direction === DirectionDto.BUY;
    const entry = dto.entryPrice;
    const newTp = dto.newPrice;

    if (isLong) {
      if (newTp <= entry) {
        throw new BadRequestException(`[Error de TP] El Take Profit (${newTp}) debe ser mayor al precio de entrada (${entry}) en un Long.`);
      }
    } else {
      if (newTp >= entry) {
        throw new BadRequestException(`[Error de TP] El Take Profit (${newTp}) debe ser menor al precio de entrada (${entry}) en un Short.`);
      }
    }
  }
}
