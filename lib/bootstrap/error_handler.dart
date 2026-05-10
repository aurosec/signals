// ═══════════════════════════════════════════════════════════════
// lib/bootstrap/error_handler.dart
// 
// Manejo global de errores no capturados
// Integra FlutterError + runZonedGuarded + Crashlytics
// ═══════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'flavor_config.dart';

class ErrorHandler {
  const ErrorHandler._();

  /// Configura la captura de errores de Flutter (widgets, rendering, etc.)
  static void setupFlutterErrorHandler() {
    FlutterError.onError = (FlutterErrorDetails details) {
      // En debug: mostrar en consola para desarrollo rápido
      if (kDebugMode) {
        FlutterError.presentError(details);
        return;
      }
      
      // En producción: enviar a Crashlytics si está habilitado y soportado
      if (!kIsWeb && FlavorConfig.current.enableCrashReporting) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      }
    };
  }

  /// Configura la captura de errores asíncronos de Dart
  static void setupAsyncErrorHandler() {
    // Nota: Esto se usa DENTRO de runZonedGuarded, no se llama directamente
  }

  /// Handler para errores capturados por runZonedGuarded
  static void handleAsyncError(Object error, StackTrace stack) {
    // En debug: imprimir con contexto adicional
    if (kDebugMode) {
      debugPrint('🚨 ASYNC ERROR: $error');
      debugPrint('📋 Stack: $stack');
      return;
    }
    
    // En producción: registrar en Crashlytics si está habilitado y soportado
    if (!kIsWeb && FlavorConfig.current.enableCrashReporting) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        fatal: true,
        reason: 'Unhandled async error',
      );
    }
  }

  /// Wrapper para ejecutar la app con captura de errores global
  static Future<void> runWithGuardedZone(Future<void> Function() body) async {
    await runZonedGuarded(
      body,
      handleAsyncError,
    );
  }
}
