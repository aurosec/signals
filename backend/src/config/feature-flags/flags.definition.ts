// ═══════════════════════════════════════════════════════════════
// src/config/feature-flags/flags.definition.ts
//
// Definición de todos los feature flags del sistema.
// Un solo archivo — si agregas un flag aquí, TypeScript lo
// exige en todos los lugares donde se usa FlagKey.
//
// FILOSOFÍA:
//   - Los flags controlan COMPORTAMIENTO, no visibilidad de UI.
//   - Cada flag tiene un defaultValue seguro (generalmente false).
//   - byEnv permite valores distintos por entorno sin redeploy.
//   - rollout (0-100) activa el flag para un % de usuarios,
//     consistente por UID (mismo usuario siempre ve lo mismo).
// ═══════════════════════════════════════════════════════════════

export interface FlagDefinition {
  /** Clave en variables de entorno. Se busca como FLAG_{envKey}. */
  envKey: string;

  /** Descripción legible — útil para el endpoint de introspección. */
  description: string;

  /** Valor si no hay ninguna otra configuración. SIEMPRE seguro. */
  defaultValue: boolean;

  /** Override por entorno. Si el entorno no está aquí, usa defaultValue. */
  byEnv?: Partial<Record<'development' | 'staging' | 'production', boolean>>;

  /**
   * Rollout gradual por porcentaje de usuarios (0-100).
   * Solo aplica si se pasa un uid en el contexto.
   * El hash es determinista: mismo uid → siempre mismo resultado.
   */
  rollout?: number;
}

// ── Definición de flags ──────────────────────────────────────

export const FLAGS = {

  ENABLE_PRICE_FEED_AUTOMATION: {
    envKey: 'ENABLE_PRICE_FEED_AUTOMATION',
    description: 'Activa el motor automático de TP/SL via price feeds (Binance/Forex)',
    defaultValue: false,
    byEnv: {
      development: true,   // Activo en dev para probar
      staging:     false,  // Off en staging hasta validar
      production:  false,  // Activar manualmente en prod
    },
  },

  ENABLE_WS_REALTIME: {
    envKey: 'ENABLE_WS_REALTIME',
    description: 'Activa el WebSocket Gateway para push en tiempo real a Flutter',
    defaultValue: false,
    byEnv: {
      development: true,
      staging:     true,
      production:  false,  // Activar cuando WebSocket esté probado en staging
    },
  },

  ENABLE_DLQ_AUTO_RETRY: {
    envKey: 'ENABLE_DLQ_AUTO_RETRY',
    description: 'Activa el retry automático de eventos en Dead Letter Queue',
    defaultValue: false,
    byEnv: {
      development: true,
      staging:     false,
      production:  false,
    },
  },

  ENABLE_PROJECTION_SNAPSHOTS: {
    envKey: 'ENABLE_PROJECTION_SNAPSHOTS',
    description: 'Activa el cache de snapshots en Redis para replay de proyecciones',
    defaultValue: false,
    byEnv: {
      development: true,
      staging:     true,
      production:  false,  // Activar cuando Redis esté validado en prod
    },
  },

  ENABLE_ADMIN_BROADCAST: {
    envKey: 'ENABLE_ADMIN_BROADCAST',
    description: 'Permite al admin enviar mensajes broadcast a todos los usuarios',
    defaultValue: false,
    byEnv: {
      development: true,
      staging:     true,
      production:  false,
    },
  },

  ENABLE_SIGNAL_SANDBOX: {
    envKey: 'ENABLE_SIGNAL_SANDBOX',
    description: 'Activa el modo sandbox para preview de señales antes de publicar',
    defaultValue: false,
    byEnv: {
      development: true,
      staging:     true,
      production:  false,
    },
  },

  ENABLE_NEW_PROJECTION_ALGORITHM: {
    envKey: 'ENABLE_NEW_PROJECTION_ALGORITHM',
    description: 'Usa el nuevo algoritmo de proyección con snapshots integrados (rollout gradual)',
    defaultValue: false,
    rollout: 10,  // 10% de usuarios en todos los entornos
  },

  ENABLE_VIP_ANALYTICS: {
    envKey: 'ENABLE_VIP_ANALYTICS',
    description: 'Muestra analytics avanzados a usuarios con rol admin/trader',
    defaultValue: false,
    byEnv: {
      development: true,
      staging:     true,
      production:  true,  // Ya probado — activo en prod
    },
  },

} as const satisfies Record<string, FlagDefinition>;

// Tipo derivado automáticamente de las claves del objeto
export type FlagKey = keyof typeof FLAGS;
