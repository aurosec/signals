// src/notifications/controllers/notification.controller.ts

import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Put,
  Post,
  Req,
  // UseGuards,
} from '@nestjs/common';

import { TokenService } from '../services/token.service';
import { TopicService, TopicPreferences } from '../services/topic.service';
import { NotificationService } from '../services/notification.service';
// Asume que tienes un FirebaseAuthGuard en tu SharedModule
// import { FirebaseAuthGuard } from '../../shared/guards/firebase-auth.guard';

// ─── DTOs ─────────────────────────────────────────────────────────────────────

class RegisterTokenDto {
  token: string;
  platform: 'ios' | 'android';
  deviceModel?: string;
  appVersion?: string;
}

class UpdatePreferencesDto {
  token: string;
  preferences: TopicPreferences;
}

class DeactivateTokenDto {
  token: string;
}

// ─── Controller ───────────────────────────────────────────────────────────────

// @UseGuards(FirebaseAuthGuard)  ← Descomenta cuando integres tu guard
@Controller('notifications')
export class NotificationController {
  constructor(
    private readonly tokenService: TokenService,
    private readonly topicService: TopicService,
    private readonly notificationService: NotificationService,
  ) {}

  // ── POST /notifications/token ──────────────────────────────────────────────
  // Flutter lo llama al login o cuando FCM genera un nuevo token

  @Post('token')
  @HttpCode(HttpStatus.OK)
  async registerToken(
    @Body() dto: RegisterTokenDto,
    @Req() req: any,
  ) {
    const uid = req.user?.uid ?? 'test-uid'; // req.user viene del FirebaseAuthGuard
    const isVip = req.user?.isVip ?? false;

    // 1. Guardar token en Firestore
    await this.tokenService.upsertToken(uid, dto.token, dto.platform, {
      deviceModel: dto.deviceModel,
      appVersion: dto.appVersion,
    });

    // 2. Suscribir a topics por defecto
    await this.topicService.subscribeOnLogin(dto.token, isVip);

    return { success: true, message: 'Token registered' };
  }

  // ── DELETE /notifications/token ────────────────────────────────────────────
  // Flutter lo llama al hacer logout

  @Delete('token')
  @HttpCode(HttpStatus.OK)
  async deactivateToken(
    @Body() dto: DeactivateTokenDto,
    @Req() req: any,
  ) {
    const uid = req.user?.uid ?? 'test-uid';
    await this.tokenService.deactivateToken(uid, dto.token);

    return { success: true, message: 'Token deactivated' };
  }

  // ── PUT /notifications/preferences ────────────────────────────────────────
  // Flutter lo llama cuando el usuario cambia sus preferencias de mercado

  @Put('preferences')
  @HttpCode(HttpStatus.OK)
  async updatePreferences(
    @Body() dto: UpdatePreferencesDto,
    @Req() req: any,
  ) {
    const isVip = req.user?.isVip ?? false;

    await this.topicService.applyPreferences(
      dto.token,
      dto.preferences,
      isVip,
    );

    return { success: true, message: 'Preferences updated' };
  }

  // ── GET /notifications/queue-stats ────────────────────────────────────────
  // Admin panel — estado de la queue de notificaciones

  @Get('queue-stats')
  async getQueueStats() {
    return this.notificationService.getQueueStats();
  }
}
