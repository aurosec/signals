// ═══════════════════════════════════════════════════════════════
// src/health/indicators/firebase-auth.indicator.ts
//
// Verifica que el Firebase Admin SDK está inicializado y que
// el servicio de Auth responde correctamente.
//
// Estrategia: getUser() con un UID que deliberadamente no existe.
// Firebase Auth siempre responde (auth/user-not-found) lo que
// confirma que el SDK está vivo y la conexión funciona.
// Si lanza otro error → degraded.
// ═══════════════════════════════════════════════════════════════

import { Injectable, Logger } from '@nestjs/common';
import { HealthIndicator, HealthIndicatorResult } from '@nestjs/terminus';
import * as admin from 'firebase-admin';
import { INDICATOR_TIMEOUT_MS } from '../health.types';

// UID que nunca va a existir — solo para probar que Auth responde
const PROBE_UID = '__health_probe_uid__';

@Injectable()
export class FirebaseAuthIndicator extends HealthIndicator {
  private readonly logger = new Logger(FirebaseAuthIndicator.name);

  async isHealthy(key: string): Promise<HealthIndicatorResult> {
    const startedAt = Date.now();

    // Primero verificar que el SDK está inicializado.
    // Si no hay apps registradas, Firebase tira antes de conectar.
    if (admin.apps.length === 0) {
      this.logger.error('Firebase Admin SDK not initialized');
      return this.getStatus(key, false, {
        status: 'down',
        message: 'Firebase Admin SDK not initialized',
        code: 'SDK_NOT_INITIALIZED',
      });
    }

    try {
      await Promise.race([
        // getUser con UID inexistente confirma que Auth responde.
        // auth/user-not-found es la respuesta ESPERADA y válida.
        admin.auth().getUser(PROBE_UID).catch((err) => {
          if (err.code === 'auth/user-not-found') return; // ✅ Esperado
          throw err; // Cualquier otro error es real
        }),
        new Promise<never>((_, reject) =>
          setTimeout(
            () => reject(new Error(`Firebase Auth timeout after ${INDICATOR_TIMEOUT_MS}ms`)),
            INDICATOR_TIMEOUT_MS,
          ),
        ),
      ]);

      const latency = Date.now() - startedAt;

      this.logger.debug(`Firebase Auth check passed in ${latency}ms`);

      return this.getStatus(key, true, {
        status: 'up',
        latency_ms: latency,
        apps_registered: admin.apps.length,
      });

    } catch (error) {
      const latency = Date.now() - startedAt;

      this.logger.warn(`Firebase Auth check failed after ${latency}ms`, {
        error: error.message,
        code: error.code,
      });

      return this.getStatus(key, false, {
        status: 'down',
        latency_ms: latency,
        message: error.message,
        code: error.code ?? 'UNKNOWN',
      });
    }
  }
}
