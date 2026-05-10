import {
  Injectable,
  CanActivate,
  ExecutionContext,
  Logger,
  UnauthorizedException,
  ForbiddenException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Request } from 'express';
import { FirebaseAuthService, DecodedIdToken } from './firebase-auth.service';
import { AdminService, AdminRole } from './admin.service';
import { ROLES_KEY, PERMISSIONS_KEY } from './admin.decorator';

@Injectable()
export class AdminGuard implements CanActivate {
  private readonly logger = new Logger(AdminGuard.name);

  constructor(
    private readonly reflector: Reflector,
    private readonly firebaseAuth: FirebaseAuthService,
    private readonly adminService: AdminService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<Request>();
    
    // 1. Extraer token del header Authorization
    const token = this.extractTokenFromHeader(request);
    if (!token) {
      throw new UnauthorizedException('Missing authentication token');
    }

    // 2. Verificar y decodificar token Firebase
    let decoded: DecodedIdToken;
    try {
      // checkRevoked = false por performance; usar true solo en endpoints críticos
      decoded = await this.firebaseAuth.verifyIdToken(token, false);
    } catch (error) {
      this.logger.warn(`Auth guard: token verification failed`, {
        path: request.path,
        method: request.method,
        error: error.message,
      });
      throw error; // Ya está mapeado a UnauthorizedException en el servicio
    }

    // 3. Adjuntar usuario decodificado al request (para uso en controllers)
    request['user'] = decoded;

    // 4. Verificar roles requeridos (si el endpoint los especifica)
    const requiredRole = this.reflector.get<AdminRole | undefined>(
      ROLES_KEY,
      context.getHandler(),
    );

    if (requiredRole) {
      try {
        const admin = await this.adminService.verifyAdmin(decoded.uid, requiredRole);
        request['admin'] = admin; // Adjuntar para uso posterior
        this.logger.debug(`Admin access granted: ${decoded.uid} as ${admin.role}`);
      } catch (error) {
        this.logger.warn(`Admin guard: role verification failed`, {
          uid: decoded.uid,
          requiredRole,
          error: error.message,
        });
        throw error; // ForbiddenException o NotFoundException
      }
    }

    // 5. Verificar permisos granulares (si el endpoint los especifica)
    const requiredPermissions = this.reflector.get<string[] | undefined>(
      PERMISSIONS_KEY,
      context.getHandler(),
    );

    if (requiredPermissions?.length) {
      const hasAll = await Promise.all(
        requiredPermissions.map((perm) =>
          this.adminService.verifyPermission(decoded.uid, perm),
        ),
      ).then((results) => results.every((r) => r));

      if (!hasAll) {
        this.logger.warn(`Admin guard: permission check failed`, {
          uid: decoded.uid,
          requiredPermissions,
        });
        throw new ForbiddenException('Insufficient permissions');
      }
    }

    // ✅ Todas las validaciones pasaron
    return true;
  }

  private extractTokenFromHeader(request: Request): string | undefined {
    const [type, token] = request.headers.authorization?.split(' ') ?? [];
    return type === 'Bearer' ? token : undefined;
  }
}
