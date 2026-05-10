import { Injectable, Logger, UnauthorizedException } from '@nestjs/common';
import * as admin from 'firebase-admin';

export interface DecodedIdToken extends admin.auth.DecodedIdToken {
  uid: string;
  email?: string;
  email_verified?: boolean;
  tier?: 'free' | 'vip' | 'premium'; // Custom claims
}

@Injectable()
export class FirebaseAuthService {
  private readonly logger = new Logger(FirebaseAuthService.name);
  private readonly auth: admin.auth.Auth;

  constructor() {
    // Firebase Admin SDK ya está inicializado en main.ts
    this.auth = admin.auth();
  }

  /**
   * Verificar y decodificar un Firebase ID Token
   * @param token El ID token recibido del cliente (Bearer xxx)
   * @param checkRevoked Opcional: verificar si el token fue revocado (más lento)
   */
  async verifyIdToken(token: string, checkRevoked = false): Promise<DecodedIdToken> {
    try {
      const decoded = await this.auth.verifyIdToken(token, checkRevoked);
      
      // Log de auditoría (sin datos sensibles)
      this.logger.debug(`Token verified: uid=${decoded.uid}, email=${decoded.email}`);
      
      return decoded as DecodedIdToken;
    } catch (error) {
      this.logger.warn(`Token verification failed: ${error.message}`, {
        errorCode: error.code,
        uid: error.uid,
      });

      // Mapear errores de Firebase a HTTP exceptions
      switch (error.code) {
        case 'auth/argument-error':
        case 'auth/invalid-argument':
          throw new UnauthorizedException('Invalid token format');
        case 'auth/id-token-expired':
          throw new UnauthorizedException('Token expired');
        case 'auth/id-token-revoked':
          throw new UnauthorizedException('Token revoked, please re-login');
        case 'auth/invalid-credentials':
        case 'auth/credential-already-in-use':
          throw new UnauthorizedException('Invalid authentication credentials');
        default:
          throw new UnauthorizedException('Authentication failed');
      }
    }
  }

  /**
   * Obtener custom claims de un usuario (para tier/roles)
   */
  async getCustomClaims(uid: string): Promise<Record<string, any> | undefined> {
    try {
      const userRecord = await this.auth.getUser(uid);
      return userRecord.customClaims;
    } catch (error) {
      this.logger.error(`Failed to get claims for uid ${uid}`, error);
      return undefined;
    }
  }

  /**
   * Verificar si un token está en la lista de revocados (opcional, costoso)
   * Útil para logout forzoso o cambios de permisos críticos
   */
  async isTokenRevoked(token: string): Promise<boolean> {
    try {
      await this.auth.verifyIdToken(token, true); // checkRevoked = true
      return false;
    } catch (error) {
      return error.code === 'auth/id-token-revoked';
    }
  }
}
