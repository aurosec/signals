import { Module } from '@nestjs/common';
import { EventStoreService } from './events/event-store.service';
import { EventValidatorService } from './events/event-validator.service';
import { SignalProjectionService } from './projections/signal-projection.service';
import { SignalsService } from './signals.service';
import { DlqModule } from './dlq/dlq.module';
import { SnapshotModule } from './projections/snapshot.module';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [DlqModule, SnapshotModule, NotificationsModule],
  providers: [
    EventStoreService,
    EventValidatorService,
    SignalProjectionService,
    SignalsService,
  ],
  exports: [SignalsService, EventStoreService],
})
export class SignalsModule {}
