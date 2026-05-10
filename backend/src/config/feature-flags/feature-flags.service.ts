// ═══════════════════════════════════════════════════════════════
// src/config/feature-flags/feature-flags.service.ts
//
// Servicio de evaluación de feature flags.
//
// ORDEN DE PRIORIDAD (mayor a menor):
//   1. Variable de entorno FLAG_{KEY}=true|false   ← ops puede forzar sin redeploy
//   2. byEnv[entorno actual]                       ← valor por entorno
//   3. rollout % por UID                           ← gradual por usuario
//   4. defaultValue                                ← fallback seguro
//
// ROLLOUT DETERMINISTA:
//   El mismo UID siempre cae en el mismo bucket (0-99).
//   Hash: MD5(uid + ":" + flagKey) → primeros 8 hex → mod 100.
//   Esto garantiza que un usuario no "entra y sale" del rollout
//   entre requests.
// ═══════════════════════════════════════════════════════════════

import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHash } from 'crypto';
import { FLAGS, FlagKey, FlagDefinition } from './flags.definition';

export type Environment = 'development' | 'staging' | 'production';

export interface FlagContext {
  /** UID del usuario — requerido para rollout por porcentaje. */
  uid?: string;
}

export interface FlagEvaluation {
  /** Valor final del flag. */
  enabled: boolean;

  /** Por qué se tomó esta decisión — útil para debugging. */
  reason: 'env_override' | 'by_env' | 'rollout' | 'default';

  /** Detalles adicionales (bucket de rollout, entorno, etc.). */
  detail?: string;
}

@Injectable()
export class FeatureFlagsService {
  private readonly logger = new Logger(FeatureFlagsService.name);
  private readonly env: Environment;

  constructor(private readonly config: ConfigService) {
    const rawEnv = this.config.get<string>('NODE_ENV', 'development');

    // Normalizar entorno — cualquier valor desconocido cae en development
    this.env = (['development', 'staging', 'production'] as const).includes(
      rawEnv as Environment,
    )
      ? (rawEnv as Environment)
      : 'development';

    this.logger.log(`Feature flags initialized — env=${this.env}`);
  }

  // ── isEnabled ─────────────────────────────────────────────────
  // API principal. Retorna solo el booleano — para uso en código
  // donde solo importa el resultado.
  isEnabled(flagKey: FlagKey, ctx?: FlagContext): boolean {
    return this.evaluate(flagKey, ctx).enabled;
  }

  // ── evaluate ──────────────────────────────────────────────────
  // Retorna el valor Y la razón. Útil para logs de debugging
  // y para el endpoint de introspección del admin panel.
  evaluate(flagKey: FlagKey, ctx?: FlagContext): FlagEvaluation {
    const flag = FLAGS[flagKey] as FlagDefinition;

    // ── 1. Override por variable de entorno ───────────────────
    // Ops puede forzar un flag sin redeploy:
    //   FLAG_ENABLE_PRICE_FEED_AUTOMATION=true
    const envVarName = `FLAG_${flag.envKey}`;
    const envOverride = this.config.get<string>(envVarName);

    if (envOverride !== undefined) {
      const enabled = envOverride === 'true' || envOverride === '1';
      return {
        enabled,
        reason: 'env_override',
        detail: `${envVarName}=${envOverride}`,
      };
    }

    // ── 2. Valor por entorno ───────────────────────────────────
    if (flag.byEnv && this.env in flag.byEnv) {
      const enabled = flag.byEnv[this.env]!;
      return {
        enabled,
        reason: 'by_env',
        detail: `env=${this.env}`,
      };
    }

    // ── 3. Rollout por porcentaje (requiere UID) ───────────────
    if (flag.rollout !== undefined && ctx?.uid) {
      const bucket = this.computeBucket(ctx.uid, flagKey);
      const enabled = bucket < flag.rollout;
      return {
        enabled,
        reason: 'rollout',
        detail: `bucket=${bucket} threshold=${flag.rollout}%`,
      };
    }

    // ── 4. Default ────────────────────────────────────────────
    return {
      enabled: flag.defaultValue,
      reason: 'default',
    };
  }

  // ── getAllFlags ────────────────────────────────────────────────
  // Retorna el estado de todos los flags para un contexto dado.
  // Usado por el endpoint de introspección del admin panel.
  getAllFlags(ctx?: FlagContext): Record<FlagKey, FlagEvaluation> {
    return Object.fromEntries(
      (Object.keys(FLAGS) as FlagKey[]).map((key) => [
        key,
        this.evaluate(key, ctx),
      ]),
    ) as Record<FlagKey, FlagEvaluation>;
  }

  // ── getEnvironment ────────────────────────────────────────────
  getEnvironment(): Environment {
    return this.env;
  }

  // ── computeBucket ─────────────────────────────────────────────
  // Hash determinista MD5(uid:flagKey) → número 0-99.
  // Privado — solo para uso interno y tests unitarios.
  //
  // Por qué MD5 y no un hash más moderno:
  //   No es para seguridad — es para distribución uniforme 0-99.
  //   MD5 es más que suficiente y está disponible en Node.js built-in.
  computeBucket(uid: string, flagKey: string): number {
    const input = `${uid}:${flagKey}`;
    const hex = createHash('md5').update(input).digest('hex');
    // Primeros 8 caracteres hex = max 0xFFFFFFFF = 4.294.967.295
    // mod 100 → distribución uniforme 0-99
    return parseInt(hex.substring(0, 8), 16) % 100;
  }
}
