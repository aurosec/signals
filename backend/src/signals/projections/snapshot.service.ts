// ═══════════════════════════════════════════════════════════════
// src/signals/projections/snapshot.service.ts
//
// Servicio de snapshots de proyección.
//
// GARANTÍAS:
//   - Si Redis está caído: get() retorna null, save() falla silencioso.
//     La proyección se calcula desde cero — sin crash.
//   - save() es fire-and-forget: NUNCA bloquea el resultado del replay.
//   - invalidate() borra TODAS las versiones de la señal con SCAN.
//   - No usa KEYS * (peligroso en producción) — usa SCAN con cursor.
//
// ESTRUCTURA DE CLAVES REDIS:
//   snap:sig:{signalId}:{version}
//   Ejemplo: snap:sig:signal-abc-123:50
//            snap:sig:signal-abc-123:100
//
// Por qué incluir la versión en la clave:
//   - Podemos buscar el snapshot MÁS RECIENTE sin guardar metadata extra.
//   - Al invalidar, borramos todas las versiones de la señal de una vez.
//   - Si dos workers crean snapshots en paralelo, no se pisan (versiones distintas).
// ═══════════════════════════════════════════════════════════════

import { Injectable, Logger, Inject } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import Redis from 'ioredis';
import {
  ProjectionSnapshot,
  SnapshotLookup,
  ReplayContext,
  SnapshotConfig,
  SerializableProjection,
  DEFAULT_SNAPSHOT_CONFIG,
  shouldSnapshot,
  buildSnapshotKey,
  buildSnapshotPattern,
} from './snapshot.types';
import { REDIS_CLIENT } from '../../shared/redis/redis.tokens';
import { MetricsService } from '../../metrics/metrics.service';

@Injectable()
export class SnapshotService {
  private readonly logger = new Logger(SnapshotService.name);
  private readonly config: SnapshotConfig;

  constructor(
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
    configService: ConfigService,
    private readonly metrics?: MetricsService,
  ) {
    this.config = {
      intervalEvents: configService.get<number>(
        'SNAPSHOT_INTERVAL_EVENTS',
        DEFAULT_SNAPSHOT_CONFIG.intervalEvents,
      ),
      ttlSeconds: configService.get<number>(
        'SNAPSHOT_TTL_SECONDS',
        DEFAULT_SNAPSHOT_CONFIG.ttlSeconds,
      ),
      keyPrefix: configService.get<string>(
        'SNAPSHOT_KEY_PREFIX',
        DEFAULT_SNAPSHOT_CONFIG.keyPrefix,
      ),
    };

    this.logger.log(
      `Snapshot config: interval=${this.config.intervalEvents} events, ` +
      `ttl=${this.config.ttlSeconds}s`,
    );
  }

  // ── shouldCreateSnapshot ──────────────────────────────────────
  // Consulta pura — sin I/O. Determina si toca crear snapshot.
  shouldCreateSnapshot(totalEventCount: number): boolean {
    return shouldSnapshot(totalEventCount, this.config.intervalEvents);
  }

  // ── get ───────────────────────────────────────────────────────
  // Busca el snapshot más reciente de una señal en Redis.
  //
  // Usa SCAN para encontrar la clave con versión más alta.
  // SCAN es seguro en producción (no bloquea Redis como KEYS).
  //
  // Retorna null en cualquier error — el caller debe manejar
  // null como "no hay snapshot, replay desde cero".
  async get(signalId: string): Promise<ProjectionSnapshot | null> {
    try {
      const pattern = buildSnapshotPattern(this.config.keyPrefix, signalId);
      const keys = await this.scanKeys(pattern);

      if (keys.length === 0) {
        this.logger.debug(`No snapshot found for signal ${signalId}`);
        return null;
      }

      // Elegir la clave con versión más alta
      // Formato: snap:sig:{signalId}:{version}
      const latestKey = this.pickLatestKey(keys);

      const raw = await this.redis.get(latestKey);

      if (!raw) {
        // La clave existía pero TTL expiró entre el SCAN y el GET
        this.logger.debug(`Snapshot key expired mid-read: ${latestKey}`);
        return null;
      }

      const snapshot = JSON.parse(raw) as ProjectionSnapshot;

      this.logger.debug(
        `Snapshot hit: signal=${signalId} version=${snapshot.version} ` +
        `createdAt=${snapshot.createdAt}`,
      );

      return snapshot;

    } catch (error) {
      // Redis caído, JSON corrupto, timeout — todo se maneja igual:
      // retornar null y dejar que el replay funcione sin cache.
      this.logger.warn(
        `Snapshot get failed for signal ${signalId}: ${error.message}`,
      );
      return null;
    }
  }

  // ── save ──────────────────────────────────────────────────────
  // Guarda un snapshot en Redis.
  //
  // IMPORTANTE: Este método debe llamarse de forma fire-and-forget.
  // El caller NO debe esperar esta promesa — solo la lanza:
  //
  //   this.snapshots.save(signalId, state, version)
  //     .catch(err => this.logger.warn('Snapshot save failed', err));
  //
  // Si falla, lo único que perdemos es el cache — no hay pérdida de datos.
  async save(
    signalId: string,
    state: SerializableProjection,
    version: number,
  ): Promise<void> {
    const key = buildSnapshotKey(this.config.keyPrefix, signalId, version);

    const snapshot: ProjectionSnapshot = {
      signalId,
      version,
      state,
      createdAt: new Date().toISOString(),
      ttlSeconds: this.config.ttlSeconds,
    };

    try {
      // SETEX: SET + EX (TTL) en un solo comando atómico
      await this.redis.setex(
        key,
        this.config.ttlSeconds,
        JSON.stringify(snapshot),
      );

      this.logger.debug(
        `Snapshot saved: signal=${signalId} version=${version} ` +
        `ttl=${this.config.ttlSeconds}s key=${key}`,
      );

    } catch (error) {
      // No propagar — save es best-effort
      this.logger.warn(
        `Snapshot save failed: signal=${signalId} version=${version}: ${error.message}`,
      );
      throw error; // Re-lanzar para que el .catch() del caller lo registre
    }
  }

  // ── invalidate ────────────────────────────────────────────────
  // Borra TODOS los snapshots de una señal.
  // Llamar cuando se escribe un evento nuevo (el snapshot viejo
  // ya no refleja el estado actual).
  //
  // También es fire-and-forget — un snapshot expirado o borrado
  // solo significa que el próximo replay va desde cero.
  async invalidate(signalId: string): Promise<void> {
    try {
      const pattern = buildSnapshotPattern(this.config.keyPrefix, signalId);
      const keys = await this.scanKeys(pattern);

      if (keys.length === 0) {
        return; // Nada que invalidar
      }

      // DEL acepta múltiples claves en un solo comando
      await this.redis.del(...keys);

      this.logger.debug(
        `Snapshot invalidated: signal=${signalId} keys_deleted=${keys.length}`,
      );

    } catch (error) {
      this.logger.warn(
        `Snapshot invalidation failed for signal ${signalId}: ${error.message}`,
      );
      // No propagar — un snapshot stale expira por TTL de todas formas
    }
  }

  // ── buildReplayContext ─────────────────────────────────────────
  // Combina la búsqueda de snapshot con el filtrado de eventos.
  // Este es el método que usa EventStoreService — una sola llamada
  // que retorna todo lo necesario para el replay.
  //
  // @param signalId    ID de la señal
  // @param allEvents   Todos los eventos de la señal, ordenados por version ASC
  //
  // @returns ReplayContext con:
  //   - baseState: estado desde el que reducir
  //   - fromVersion: filtrar eventos con version > fromVersion
  //   - snapshotUsed: para métricas
  async buildReplayContext(
    signalId: string,
    allEvents: Array<{ version: number }>,
  ): Promise<ReplayContext> {
    const snapshot = await this.get(signalId);

    if (!snapshot) {
      this.metrics?.recordSnapshotMiss({ signal_id: signalId });
      return {
        baseState: {},
        fromVersion: 0,
        snapshotUsed: false,
      };
    }

    this.metrics?.recordSnapshotHit({ signal_id: signalId });

    // Verificar que el snapshot no es más nuevo que nuestros eventos
    // (caso raro pero posible si hay reordenamiento)
    const latestEventVersion = allEvents[allEvents.length - 1]?.version ?? 0;

    if (snapshot.version >= latestEventVersion) {
      // El snapshot ya incluye todos los eventos — sin replay necesario
      this.logger.debug(
        `Snapshot version=${snapshot.version} >= latest event=${latestEventVersion}. ` +
        'No events to replay.',
      );
      return {
        baseState: snapshot.state,
        fromVersion: snapshot.version,
        snapshotUsed: true,
      };
    }

    const remainingCount = allEvents.filter(
      (e) => e.version > snapshot.version,
    ).length;

    this.logger.debug(
      `Snapshot hit: signal=${signalId} base=v${snapshot.version} ` +
      `remaining=${remainingCount}/${allEvents.length} events`,
    );

    return {
      baseState: snapshot.state,
      fromVersion: snapshot.version,
      snapshotUsed: true,
    };
  }

  // ── SCAN helper ───────────────────────────────────────────────
  // Itera con cursor para no bloquear Redis.
  // Equivalente seguro a KEYS {pattern} en producción.
  private async scanKeys(pattern: string): Promise<string[]> {
    const keys: string[] = [];
    let cursor = '0';

    do {
      const [nextCursor, batch] = await this.redis.scan(
        cursor,
        'MATCH', pattern,
        'COUNT', '100', // Tamaño de lote — Redis puede devolver más o menos
      );
      keys.push(...batch);
      cursor = nextCursor;
    } while (cursor !== '0');

    return keys;
  }

  // ── pickLatestKey ─────────────────────────────────────────────
  // De un array de claves tipo "snap:sig:{id}:{version}",
  // retorna la de mayor versión.
  private pickLatestKey(keys: string[]): string {
    return keys.reduce((latest, key) => {
      const currentVersion = this.extractVersionFromKey(key);
      const latestVersion = this.extractVersionFromKey(latest);
      return currentVersion > latestVersion ? key : latest;
    });
  }

  // Extrae el número de versión del final de la clave.
  // snap:sig:signal-abc:50 → 50
  private extractVersionFromKey(key: string): number {
    const parts = key.split(':');
    const version = parseInt(parts[parts.length - 1], 10);
    return isNaN(version) ? 0 : version;
  }
}
