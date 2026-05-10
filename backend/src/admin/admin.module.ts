import { Module, Global } from '@nestjs/common';
import { FirebaseAuthService } from './firebase-auth.service';
import { AdminService } from './admin.service';
import { AdminGuard } from './admin.guard';
import { SignalsModule } from '../signals/signals.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { SignalsAdminController } from '../signals/controllers/signals-admin.controller';
import { AdminStatsService, AdminUsersService } from '../signals/services/admin-services';

@Global()
@Module({
  imports: [SignalsModule, NotificationsModule],
  controllers: [SignalsAdminController],
  providers: [
    FirebaseAuthService,
    AdminService,
    AdminGuard,
    AdminStatsService,
    AdminUsersService,
  ],
  exports: [
    FirebaseAuthService,
    AdminService,
    AdminGuard,
  ],
})
export class AdminModule {}
