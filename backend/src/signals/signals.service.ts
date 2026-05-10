import { Injectable } from '@nestjs/common';
import { ulid } from 'ulid';
import { EventStoreService } from './events/event-store.service';
import { SignalEventType } from './events/event.types';

@Injectable()
export class SignalsService {
  constructor(private readonly eventStore: EventStoreService) {}

  async createSignal(dto: any, adminUid: string): Promise<string> {
    const signalId = ulid();

    await this.eventStore.append({
      signalId,
      type: SignalEventType.SIGNAL_CREATED,
      data: {
        ...dto,
      },
      createdBy: `admin:${adminUid}`,
      source: 'admin_panel',
    });

    return signalId;
  }

  async activateSignal(signalId: string, adminUid: string): Promise<void> {
    await this.eventStore.append({
      signalId,
      type: SignalEventType.SIGNAL_ACTIVATED,
      data: { activatedAt: new Date() },
      createdBy: `admin:${adminUid}`,
      source: 'admin_panel',
    });
  }

  async broadcastNote(signalId: string, note: string, adminUid: string): Promise<void> {
    await this.eventStore.append({
      signalId,
      type: SignalEventType.NOTE_ADDED,
      data: { note },
      createdBy: `admin:${adminUid}`,
      source: 'admin_panel',
    });
  }
}
