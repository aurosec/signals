// ═══════════════════════════════════════════════════════════════
// src/health/health.module.ts
//
// Módulo autónomo. Solo necesita estar en imports[] de AppModule.
// No depende de ningún otro módulo del proyecto.
// ═══════════════════════════════════════════════════════════════

import { Module } from '@nestjs/common';
import { TerminusModule } from '@nestjs/terminus';
import { HealthController } from './health.controller';
import { HealthService } from './health.service';
import { FirestoreIndicator } from './indicators/firestore.indicator';
import { FirebaseAuthIndicator } from './indicators/firebase-auth.indicator';

@Module({
  imports: [
    // TerminusModule provee HealthCheckService y la infraestructura
    // de indicadores. No requiere configuración adicional.
    TerminusModule,
  ],
  controllers: [HealthController],
  providers: [
    HealthService,
    FirestoreIndicator,
    FirebaseAuthIndicator,
  ],
  // No exportamos nada — este módulo es autónomo.
  // Si en el futuro quieres verificar salud desde otro módulo,
  // exporta HealthService aquí.
})
export class HealthModule {}
