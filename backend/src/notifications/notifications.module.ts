// src/notifications/notifications.module.ts

import { Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bullmq';
import { ConfigModule, ConfigService } from '@nestjs/config';

import { NotificationWorker } from './workers/notification.worker';
import { NotificationService } from './services/notification.service';
import { TokenService } from './services/token.service';
import { TopicService } from './services/topic.service';
import { NotificationController } from './controllers/notification.controller';
import {
  NotificationBuilder,
  TargetResolver,
  AntiSpamGuard,
  DeliveryManager,
} from './engine/notification.engine';

// Importa tus módulos compartidos existentes
import { SharedModule } from '../shared/shared.module';
import { FirestoreModule } from '../firestore/firestore.module';

export const NOTIFICATION_QUEUE = 'notification-queue';

@Module({
  imports: [
    SharedModule,
    FirestoreModule,
    // BullMQ usa tu Redis existente — sin infraestructura nueva
    BullModule.registerQueueAsync({
      name: NOTIFICATION_QUEUE,
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        connection: {
          host: config.get<string>('REDIS_HOST', 'localhost'),
          port: config.get<number>('REDIS_PORT', 6379),
          password: config.get<string>('REDIS_PASSWORD'),
          tls: config.get<string>('NODE_ENV') === 'production'
            ? { rejectUnauthorized: false }
            : undefined,
        },
        defaultJobOptions: {
          attempts: 3,                    // 3 intentos antes de DLQ
          backoff: {
            type: 'exponential',
            delay: 2000,                  // 2s → 4s → 8s
          },
          removeOnComplete: { count: 100 }, // Guarda últimos 100 jobs exitosos
          removeOnFail: false,            // Los fallidos van al DLQ, no se borran
        },
      }),
    }),
  ],
  controllers: [NotificationController],
  providers: [
    NotificationService,
    TokenService,
    TopicService,
    NotificationWorker,
    NotificationBuilder,
    TargetResolver,
    AntiSpamGuard,
    DeliveryManager,
  ],
  exports: [
    NotificationService,  // Lo usa EventStoreService
    TokenService,         // Lo usa AuthModule al login
    TopicService,         // Lo usa el endpoint de preferencias
  ],
})
export class NotificationsModule {}
