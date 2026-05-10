// ═══════════════════════════════════════════════════════════════
// src/config/feature-flags/feature-flags.module.ts
//
// @Global() — FeatureFlagsService disponible en toda la app
// sin que cada módulo importe FeatureFlagsModule.
// ═══════════════════════════════════════════════════════════════

import { Global, Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { FeatureFlagsService } from './feature-flags.service';
import { FeatureFlagsController } from './feature-flags.controller';

@Global()
@Module({
  imports: [ConfigModule],
  controllers: [FeatureFlagsController],
  providers: [FeatureFlagsService],
  exports: [FeatureFlagsService],
})
export class FeatureFlagsModule {}
