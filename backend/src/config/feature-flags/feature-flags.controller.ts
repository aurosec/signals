// ═══════════════════════════════════════════════════════════════
// src/config/feature-flags/feature-flags.controller.ts
//
// Endpoint de introspección de feature flags.
// Solo accesible por admins — permite ver el estado de todos
// los flags en producción sin hacer SSH al servidor.
//
// GET /flags          → estado de todos los flags (contexto global)
// GET /flags/:flagKey → estado de un flag específico
// ═══════════════════════════════════════════════════════════════

import {
  Controller,
  Get,
  Param,
  Req,
  UseGuards,
  NotFoundException,
  Logger,
} from '@nestjs/common';
import { Request } from 'express';
import { FeatureFlagsService } from './feature-flags.service';
import { FLAGS, FlagKey } from './flags.definition';
import { AdminGuard } from '../../admin/admin.guard';

@Controller('flags')
@UseGuards(AdminGuard)
export class FeatureFlagsController {
  private readonly logger = new Logger(FeatureFlagsController.name);

  constructor(private readonly flags: FeatureFlagsService) {}

  // GET /flags — estado de todos los flags
  // Útil para el admin panel y para debugging en producción.
  @Get()
  getAllFlags(@Req() req: Request) {
    const adminUid = (req as any).user?.uid;

    this.logger.debug(`Flag introspection requested by ${adminUid}`);

    const evaluations = this.flags.getAllFlags({ uid: adminUid });

    return {
      environment: this.flags.getEnvironment(),
      timestamp: new Date().toISOString(),
      flags: evaluations,
    };
  }

  // GET /flags/:flagKey — estado de un flag específico
  // Permite verificar un flag individual con su razón de evaluación.
  @Get(':flagKey')
  getFlag(
    @Param('flagKey') flagKey: string,
    @Req() req: Request,
  ) {
    // Validar que el flagKey existe
    if (!(flagKey in FLAGS)) {
      throw new NotFoundException(
        `Flag '${flagKey}' does not exist. ` +
        `Available flags: ${Object.keys(FLAGS).join(', ')}`,
      );
    }

    const adminUid = (req as any).user?.uid;
    const evaluation = this.flags.evaluate(flagKey as FlagKey, { uid: adminUid });

    return {
      key: flagKey,
      description: FLAGS[flagKey as FlagKey].description,
      environment: this.flags.getEnvironment(),
      ...evaluation,
      timestamp: new Date().toISOString(),
    };
  }
}
