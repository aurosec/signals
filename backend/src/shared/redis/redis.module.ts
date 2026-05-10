// ═══════════════════════════════════════════════════════════════
// src/shared/redis/redis.module.ts
//
// Módulo global de Redis. Una sola conexión compartida por toda la app.
//
// DISEÑO DE RESILIENCIA:
//   Si Redis no está disponible, el módulo NO lanza error al arrancar.
//   Los servicios que inyectan REDIS_CLIENT manejan el null/error
//   individualmente — la app sigue funcionando sin cache.
//
//   Este módulo es @Global() para que solo se importe UNA VEZ
//   en AppModule y esté disponible en cualquier otro módulo.
// ═══════════════════════════════════════════════════════════════

import { Global, Module, Logger } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import Redis from 'ioredis';
import { REDIS_CLIENT } from './redis.tokens';

const logger = new Logger('RedisModule');

@Global()
@Module({
  imports: [ConfigModule],
  providers: [
    {
      provide: REDIS_CLIENT,
      useFactory: (config: ConfigService): Redis => {
        const url = config.get<string>('REDIS_URL', 'redis://localhost:6379');

        const client = new Redis(url, {
          // Reintentar conexión con backoff — no explotar en startup
          retryStrategy: (times: number) => {
            if (times > 5) {
              logger.error(
                `Redis connection failed after ${times} attempts. ` +
                'Snapshot cache will be disabled.',
              );
              return null; // Dejar de reintentar — null = no retry
            }
            const delay = Math.min(times * 500, 3_000);
            logger.warn(`Redis retry attempt ${times}, waiting ${delay}ms`);
            return delay;
          },

          // Evitar que requests pendientes acumulen sin límite
          maxRetriesPerRequest: 1,

          // Timeout corto — si Redis no responde en 2s, fallar rápido
          connectTimeout: 2_000,
          commandTimeout: 1_500,

          // No lanzar error si el servidor cierra la conexión
          lazyConnect: false,

          // Nombre para identificar esta conexión en Redis MONITOR
          connectionName: 'signalstrading-snapshots',
        });

        client.on('connect', () => {
          logger.log('Redis connected');
        });

        client.on('error', (err: Error) => {
          // Loguear pero no propagar — ioredis maneja reconexión internamente
          logger.warn(`Redis error: ${err.message}`);
        });

        client.on('close', () => {
          logger.warn('Redis connection closed');
        });

        return client;
      },
      inject: [ConfigService],
    },
  ],
  exports: [REDIS_CLIENT],
})
export class RedisModule {}
