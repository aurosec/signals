import { Module } from '@nestjs/common';
import { HttpModule } from '@nestjs/axios';
import { SignalsModule } from '../signals/signals.module';
import { FirestoreModule } from '../firestore/firestore.module';
import { PriceFeedService } from './services/price-feed.service';
import { SignalMonitorService } from './services/signal-monitor.service';
import { FeatureFlagsModule } from '../config/feature-flags/feature-flags.module';

@Module({
  imports: [
    HttpModule,
    SignalsModule,
    FirestoreModule,
    FeatureFlagsModule,
  ],
  providers: [PriceFeedService, SignalMonitorService],
})
export class EngineModule {}
