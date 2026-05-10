// src/notifications/services/token.service.ts

import { Injectable, Logger } from '@nestjs/common';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

export interface FcmTokenRecord {
  token: string;
  uid: string;
  platform: 'ios' | 'android';
  deviceModel?: string;
  appVersion?: string;
  createdAt: FirebaseFirestore.FieldValue;
  updatedAt: FirebaseFirestore.FieldValue;
  isActive: boolean;
}

@Injectable()
export class TokenService {
  private readonly logger = new Logger(TokenService.name);
  private readonly db = getFirestore();

  // ── Registrar o actualizar un token ──────────────────────────────────────

  async upsertToken(
    uid: string,
    token: string,
    platform: 'ios' | 'android',
    meta?: { deviceModel?: string; appVersion?: string },
  ): Promise<void> {
    try {
      // Subcollección por usuario → escala sin indices globales
      const ref = this.db
        .collection('users')
        .doc(uid)
        .collection('fcm_tokens')
        .doc(token); // El token mismo como ID = deduplicación automática

      await ref.set(
        {
          token,
          uid,
          platform,
          deviceModel: meta?.deviceModel ?? null,
          appVersion: meta?.appVersion ?? null,
          updatedAt: FieldValue.serverTimestamp(),
          isActive: true,
          // createdAt solo se setea la primera vez (merge)
        },
        { merge: true },
      );

      // Primera vez: setear createdAt
      const doc = await ref.get();
      if (!doc.data()?.createdAt) {
        await ref.update({ createdAt: FieldValue.serverTimestamp() });
      }

      this.logger.log(`Token upserted for uid=${uid} platform=${platform}`);
    } catch (error) {
      this.logger.error(`Failed to upsert token for uid=${uid}`, error);
      throw error;
    }
  }

  // ── Desactivar token (logout o token inválido) ────────────────────────────

  async deactivateToken(uid: string, token: string): Promise<void> {
    try {
      await this.db
        .collection('users')
        .doc(uid)
        .collection('fcm_tokens')
        .doc(token)
        .update({ isActive: false, updatedAt: FieldValue.serverTimestamp() });

      this.logger.log(`Token deactivated for uid=${uid}`);
    } catch (error) {
      this.logger.warn(`Could not deactivate token for uid=${uid}`, error);
    }
  }

  // ── Marcar token como inválido (FCM lo rechazó) ───────────────────────────
  // Se llama desde el worker cuando FCM retorna registration-token-not-registered

  async markTokenInvalid(uid: string, token: string): Promise<void> {
    await this.deactivateToken(uid, token);
    this.logger.warn(`Token marked invalid (FCM rejected) uid=${uid}`);
  }

  // ── Obtener tokens activos de un usuario ──────────────────────────────────

  async getActiveTokens(uid: string): Promise<string[]> {
    const snap = await this.db
      .collection('users')
      .doc(uid)
      .collection('fcm_tokens')
      .where('isActive', '==', true)
      .get();

    return snap.docs.map((doc) => doc.data().token as string);
  }

  // ── Obtener tokens de múltiples usuarios (batch) ──────────────────────────
  // Usado para notificaciones segmentadas (ej: todos los VIP de crypto)

  async getTokensForUsers(uids: string[]): Promise<Map<string, string[]>> {
    const result = new Map<string, string[]>();

    // Firestore limita a 10 uids por consulta 'in' → batches de 10
    const BATCH_SIZE = 10;
    for (let i = 0; i < uids.length; i += BATCH_SIZE) {
      const batch = uids.slice(i, i + BATCH_SIZE);

      // Consulta tokens de todos los usuarios del batch en una sola query
      const snap = await this.db
        .collectionGroup('fcm_tokens')
        .where('uid', 'in', batch)
        .where('isActive', '==', true)
        .get();

      for (const doc of snap.docs) {
        const data = doc.data();
        const uid = data.uid as string;
        const token = data.token as string;

        if (!result.has(uid)) result.set(uid, []);
        result.get(uid)!.push(token);
      }
    }

    return result;
  }

  // ── Obtener UIDs suscritos a un mercado/tier ──────────────────────────────
  // Para notificaciones segmentadas sin usar Topics (control total)

  async getUidsForSegment(params: {
    market?: 'crypto' | 'forex' | 'stocks' | 'commodities';
    tier?: 'free' | 'vip';
  }): Promise<string[]> {
    let query: FirebaseFirestore.Query = this.db.collection('users');

    if (params.market) {
      query = query.where(
        `notificationPreferences.markets.${params.market}`,
        '==',
        true,
      );
    }

    if (params.tier) {
      query = query.where('tier', '==', params.tier);
    }

    const snap = await query.get();
    return snap.docs.map((doc) => doc.id);
  }
}
