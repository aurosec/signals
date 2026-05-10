// ═══════════════════════════════════════════════════════════════
// src/signals/dlq/dlq.module.ts
// ═══════════════════════════════════════════════════════════════

import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { DlqService } from './dlq.service';
import { DlqController } from './dlq.controller';
import { DlqConfig } from './dlq.types';
import { MetricsModule } from '../../metrics/metrics.module';
import { MetricsService } from '../../metrics/metrics.service';
import { FeatureFlagsService } from '../../config/feature-flags/feature-flags.service';

@Module({
  imports: [ConfigModule],
  controllers: [DlqController],
  providers: [
    {
      provide: DlqService,
      useFactory: (flags: FeatureFlagsService, config: ConfigService, metrics: MetricsService): DlqService => {
        const dlqConfig: Partial<DlqConfig> = {
          maxRetries: config.get<number>('DLQ_MAX_RETRIES', 3),
          baseRetryDelayMs: config.get<number>('DLQ_BASE_RETRY_DELAY_MS', 30_000),
          backoffMultiplier: config.get<number>('DLQ_BACKOFF_MULTIPLIER', 2),
        };
        return new DlqService(flags, dlqConfig, metrics);
      },
      inject: [FeatureFlagsService, ConfigService, MetricsService],
    },
  ],
  // DlqService exportado para que EventStoreService lo inyecte
  exports: [DlqService],
})
export class DlqModule {}
