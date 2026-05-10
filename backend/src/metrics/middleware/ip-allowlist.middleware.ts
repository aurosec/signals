// ═══════════════════════════════════════════════════════════════
// src/metrics/middleware/ip-allowlist.middleware.ts
//
// Protección del endpoint /metrics por IP.
//
// Por qué IP y no Firebase Auth:
//   Prometheus scraper no tiene usuario de Firebase. No puede
//   obtener un ID token. La forma estándar de proteger /metrics
//   es por IP del servidor de Prometheus o por red interna.
//
// Por qué no un puerto separado:
//   El plan anterior creaba un segundo AppModule para el puerto 9090.
//   Eso inicializa Firebase dos veces y duplica todas las conexiones.
//   Un middleware en el mismo proceso es más simple y más correcto.
//
// Configuración:
//   METRICS_ALLOWED_IPS=127.0.0.1,::1,10.0.0.5
//   Si está vacío → solo localhost (127.0.0.1 y ::1).
//   Si es "*" → sin restricción (solo para desarrollo local).
// ═══════════════════════════════════════════════════════════════

import {
  Injectable,
  NestMiddleware,
  Logger,
  ForbiddenException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Request, Response, NextFunction } from 'express';

@Injectable()
export class IpAllowlistMiddleware implements NestMiddleware {
  private readonly logger = new Logger(IpAllowlistMiddleware.name);
  private readonly allowedIps: Set<string>;
  private readonly allowAll: boolean;

  constructor(private readonly config: ConfigService) {
    const raw = this.config.get<string>('METRICS_ALLOWED_IPS', '');

    // Modo sin restricción solo para desarrollo
    if (raw === '*') {
      this.allowAll = true;
      this.allowedIps = new Set();
      this.logger.warn(
        'METRICS_ALLOWED_IPS=* — /metrics is open to all IPs. ' +
        'Do NOT use this in production.',
      );
      return;
    }

    this.allowAll = false;

    // IPs por defecto: loopback IPv4 e IPv6
    const defaults = ['127.0.0.1', '::1', '::ffff:127.0.0.1'];

    const configured = raw
      .split(',')
      .map((ip) => ip.trim())
      .filter(Boolean);

    this.allowedIps = new Set([...defaults, ...configured]);

    this.logger.log(
      `Metrics IP allowlist: ${[...this.allowedIps].join(', ')}`,
    );
  }

  use(req: Request, _res: Response, next: NextFunction): void {
    if (this.allowAll) {
      next();
      return;
    }

    // Obtener IP real — respetar X-Forwarded-For si hay proxy/load balancer
    const clientIp = this.extractClientIp(req);

    if (this.allowedIps.has(clientIp)) {
      next();
      return;
    }

    this.logger.warn(
      `Blocked metrics request from unauthorized IP: ${clientIp}`,
      { path: req.path, method: req.method },
    );

    throw new ForbiddenException(
      'Access to metrics endpoint is restricted',
    );
  }

  private extractClientIp(req: Request): string {
    // X-Forwarded-For puede tener múltiples IPs: "client, proxy1, proxy2"
    // El primero es el cliente original
    const forwarded = req.headers['x-forwarded-for'];
    if (forwarded) {
      const first = Array.isArray(forwarded)
        ? forwarded[0]
        : forwarded.split(',')[0];
      return first.trim();
    }

    // req.ip ya normaliza IPv4-mapped IPv6 (::ffff:127.0.0.1 → 127.0.0.1)
    // dependiendo de la configuración de Express
    return req.ip ?? req.socket.remoteAddress ?? 'unknown';
  }
}
