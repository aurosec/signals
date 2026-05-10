// ═══════════════════════════════════════════════════════════════
// src/health/health.service.ts
//
// Orquesta todos los indicadores de salud.
// Cada check corre en paralelo (Promise.all interno de terminus).
// Si UN indicador falla → status 'error' pero los demás se reportan.
// ═══════════════════════════════════════════════════════════════

import { Injectable, Logger } from '@nestjs/common';
import { HealthCheckService, HealthCheckResult } from '@nestjs/terminus';
import { FirestoreIndicator } from './indicators/firestore.indicator';
import { FirebaseAuthIndicator } from './indicators/firebase-auth.indicator';

@Injectable()
export class HealthService {
  private readonly logger = new Logger(HealthService.name);

  constructor(
    private readonly health: HealthCheckService,
    private readonly firestoreIndicator: FirestoreIndicator,
    private readonly authIndicator: FirebaseAuthIndicator,
  ) {}

  // ── Health completo — para monitoreo externo ───────────────
  // Retorna 200 si todos los indicadores están 'up'.
  // Retorna 503 si al menos uno falla (terminus lo maneja).
  async check(): Promise<HealthCheckResult> {
    const result = await this.health.check([
      () => this.firestoreIndicator.isHealthy('firestore'),
      () => this.authIndicator.isHealthy('firebase_auth'),
    ]);

    // Log estructurado post-check para trazabilidad
    const isHealthy = result.status === 'ok';
    const logMethod = isHealthy ? 'log' : 'warn';

    this.logger[logMethod](`Health check: ${result.status}`, {
      firestore: result.details?.firestore?.status ?? 'unknown',
      firebase_auth: result.details?.firebase_auth?.status ?? 'unknown',
    });

    return result;
  }

  // ── Readiness — ¿listo para recibir tráfico? ──────────────
  // Más estricto que liveness: verifica Firebase.
  // Kubernetes lo usa para decidir si enrutar tráfico al pod.
  async readiness(): Promise<{ status: 'ready' | 'not_ready'; reason?: string }> {
    try {
      await this.health.check([
        () => this.firestoreIndicator.isHealthy('firestore'),
        () => this.authIndicator.isHealthy('firebase_auth'),
      ]);
      return { status: 'ready' };
    } catch {
      return {
        status: 'not_ready',
        reason: 'One or more critical dependencies are unavailable',
      };
    }
  }
}
