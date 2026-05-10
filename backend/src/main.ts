import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { ValidationPipe, Logger } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { GlobalExceptionFilter } from './shared/filters/http-exception.filter';
import * as admin from 'firebase-admin';

async function bootstrap() {
  // Inicializar Firebase Admin SDK (UNA SOLA VEZ)
  if (!admin.apps.length) {
    admin.initializeApp({
      credential: admin.credential.applicationDefault(),
    });
    Logger.log('Firebase Admin SDK initialized', 'Bootstrap');
  }

  const app = await NestFactory.create(AppModule);
  
  // ── Configuración de Swagger ──
  const config = new DocumentBuilder()
    .setTitle('Signalstrading API')
    .setDescription('Documentación de la API de Signalstrading (Backend Event Store)')
    .setVersion('1.0')
    .addBearerAuth()
    .build();
  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('api/docs', app, document);

  // ── Filtro Global de Excepciones ──
  app.useGlobalFilters(new GlobalExceptionFilter());
  
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
  
  // Habilitar CORS para el Admin Panel
  app.enableCors({
    origin: [
      'http://localhost:3000', // Next.js admin panel (dev)
      'https://admin.signalstrading.app', // Production
      'https://app.signalstrading.app', // Flutter web (si aplica)
    ],
    credentials: true,
  });
  
  // Logging de requests (opcional, útil para auditoría)
  app.use((req: any, res: any, next: any) => {
    const logger = new Logger('HTTP');
    logger.debug(`${req.method} ${req.path}`, {
      ip: req.ip,
      userAgent: req.get('user-agent'),
      admin: req['admin']?.uid, // Si pasó el guard
    });
    next();
  });
  
  const port = process.env.PORT || 3000;
  await app.listen(port);

  // ── Log de estado de flags (Fase 5) ──
  const { FeatureFlagsService } = await import('./config/feature-flags/feature-flags.service');
  
  try {
    const flags = app.get(FeatureFlagsService);
    const criticalFlags = [
      'ENABLE_PRICE_FEED_AUTOMATION',
      'ENABLE_WS_REALTIME',
      'ENABLE_DLQ_AUTO_RETRY',
      'ENABLE_PROJECTION_SNAPSHOTS',
    ];

    const logger = new Logger('Bootstrap');
    for (const key of criticalFlags) {
      const { enabled, reason, detail } = flags.evaluate(key as any);
      logger.log(`[FLAG] ${key}: ${enabled ? 'ON ✅' : 'OFF ❌'} (${reason}${detail ? ` — ${detail}` : ''})`);
    }
  } catch (err) {
    Logger.error('Failed to log feature flags', err, 'Bootstrap');
  }

  console.log(`Application is running on: http://localhost:${port}`);
}
bootstrap();
