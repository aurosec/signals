// ═══════════════════════════════════════════════════════════════
// src/signals/projections/snapshot.module.ts
//
// RedisModule debe estar importado en AppModule como @Global().
// Este módulo solo necesita exportar SnapshotService.
// ═══════════════════════════════════════════════════════════════

import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { SnapshotService } from './snapshot.service';

@Module({
  imports: [ConfigModule],
  providers: [SnapshotService],
  exports: [SnapshotService],
})
export class SnapshotModule {}
