// ═══════════════════════════════════════════════════════════════
// src/health/indicators/firestore.indicator.ts
//
// Verifica la conexión a Firestore sin necesitar un documento
// específico — evita errores de permisos en proyectos nuevos.
//
// Estrategia: listCollections() con race contra un timeout.
// Si Firestore responde en < 3s → up. Si no → down.
// ═══════════════════════════════════════════════════════════════

import { Injectable, Logger } from '@nestjs/common';
import { HealthIndicator, HealthIndicatorResult } from '@nestjs/terminus';
import * as admin from 'firebase-admin';
import { INDICATOR_TIMEOUT_MS } from '../health.types';

@Injectable()
export class FirestoreIndicator extends HealthIndicator {
  private readonly logger = new Logger(FirestoreIndicator.name);

  async isHealthy(key: string): Promise<HealthIndicatorResult> {
    const startedAt = Date.now();

    try {
      const db = admin.firestore();

      // Race entre la operación real y un timeout explícito.
      // listCollections() no requiere documentos existentes ni permisos
      // especiales — solo la conexión activa al proyecto.
      await Promise.race([
        db.listCollections(),
        new Promise<never>((_, reject) =>
          setTimeout(
            () => reject(new Error(`Firestore timeout after ${INDICATOR_TIMEOUT_MS}ms`)),
            INDICATOR_TIMEOUT_MS,
          ),
        ),
      ]);

      const latency = Date.now() - startedAt;

      this.logger.debug(`Firestore check passed in ${latency}ms`);

      return this.getStatus(key, true, {
        status: 'up',
        latency_ms: latency,
      });

    } catch (error) {
      const latency = Date.now() - startedAt;

      // Log completo solo en debug — el controller decide qué exponer
      this.logger.warn(`Firestore check failed after ${latency}ms`, {
        error: error.message,
        code: error.code,
      });

      // getStatus con false lanza HealthCheckError automáticamente.
      // El controller de terminus lo captura y retorna 503.
      return this.getStatus(key, false, {
        status: 'down',
        latency_ms: latency,
        message: error.message,
        code: error.code ?? 'UNKNOWN',
      });
    }
  }
}
