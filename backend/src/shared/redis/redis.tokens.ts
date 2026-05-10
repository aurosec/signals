// ═══════════════════════════════════════════════════════════════
// src/shared/redis/redis.tokens.ts
//
// Token de inyección para Redis.
// Usar un símbolo en vez de un string evita colisiones accidentales
// si en el futuro tienes múltiples clientes Redis (cache vs queue).
// ═══════════════════════════════════════════════════════════════

export const REDIS_CLIENT = Symbol('REDIS_CLIENT');
