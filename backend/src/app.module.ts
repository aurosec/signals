import { Module } from '@nestjs/common';
import { FirestoreModule } from './firestore/firestore.module';
import { SignalsModule } from './signals/signals.module';
import { AdminModule } from './admin/admin.module';
import { HealthModule } from './health/health.module';
import { RedisModule } from './shared/redis/redis.module';
import { MetricsModule } from './metrics/metrics.module';
import { FeatureFlagsModule } from './config/feature-flags/feature-flags.module';
import { MetricsInterceptor } from './metrics/interceptors/metrics.interceptor';
import { APP_INTERCEPTOR } from '@nestjs/core';
import { ScheduleModule } from '@nestjs/schedule';
import { EngineModule } from './engine/engine.module';
import { MarketModule } from './market/market.module';

@Module({
  imports: [
    FeatureFlagsModule,
    MetricsModule,
    RedisModule,
    FirestoreModule,
    SignalsModule,
    AdminModule,
    HealthModule,
    ScheduleModule.forRoot(),
    EngineModule,
    MarketModule,
  ],
  providers: [
    {
      provide: APP_INTERCEPTOR,
      useClass: MetricsInterceptor,
    },
  ],
})
export class AppModule {}
