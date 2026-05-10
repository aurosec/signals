// ═══════════════════════════════════════════════════════════════
// lib/bootstrap/app_bootstrap.dart
// 
// Inicialización de servicios externos: Firebase, Analytics, etc.
// Manejo robusto con fallback para entornos sin conexión
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import '../firebase_options.dart';
import 'flavor_config.dart';
import '../features/signals/data/datasources/signal_hive_adapters.dart';

class AppBootstrap {
  const AppBootstrap._();

  /// Inicializa la base de datos local Hive y traducciones
  static Future<void> initializeLocalDatabase() async {
    await Hive.initFlutter();
    await EasyLocalization.ensureInitialized();
    
    // Registrar adaptadores manuales
    Hive.registerAdapter(SignalEntityAdapter());
    Hive.registerAdapter(SignalDirectionAdapter());
    Hive.registerAdapter(SignalMarketAdapter());
    Hive.registerAdapter(SignalStatusAdapter());
    Hive.registerAdapter(TakeProfitLevelAdapter());
    Hive.registerAdapter(SignalTimeframeAdapter());
  }

  /// Inicializa Firebase con manejo de errores y configuración por entorno
  static Future<bool> initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Configurar servicios según el entorno actual
      final config = FlavorConfig.current;
      
      // Analytics: solo en staging/prod
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(
        config.enableAnalytics,
      );
      
      // Crashlytics: solo soportado en Android/iOS/macOS
      if (!kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          config.enableCrashReporting,
        );
      }

      // Evento de apertura de app (útil para métricas de engagement)
      if (config.enableAnalytics) {
        await FirebaseAnalytics.instance.logAppOpen();
      }

      if (kDebugMode) {
        debugPrint('✅ Firebase initialized: ${Firebase.apps.length} app(s)');
        debugPrint('📊 Analytics: ${config.enableAnalytics ? "ON" : "OFF"}');
        debugPrint('🔥 Crashlytics: ${config.enableCrashReporting ? "ON" : "OFF"}');
      }

      return true;
      
    } on FirebaseException catch (e, stack) {
      // Estrategia de fallback: permitir que la app continúe en modo limitado
      if (kDebugMode) {
        debugPrint('⚠️ Firebase init failed: [${e.code}] ${e.message}');
        debugPrint('📋 Stack: $stack');
        // En debug, continuar sin Firebase para no bloquear el desarrollo
        return false;
      }
      
      // En producción, registrar el error pero no crashear la app
      if (!kIsWeb && FlavorConfig.current.enableCrashReporting) {
        await FirebaseCrashlytics.instance.recordError(
          e,
          stack,
          fatal: false,
          reason: 'Firebase initialization failed',
        );
      }
      
      // La app puede continuar en modo offline/limitado
      return false;
    } catch (e, stack) {
      // Capturar cualquier otro error inesperado
      if (kDebugMode) {
        debugPrint('❌ Unexpected error in Firebase init: $e');
      }
      if (!kIsWeb && FlavorConfig.current.enableCrashReporting) {
        await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
      }
      return false;
    }
  }

  /// Registra un evento personalizado de Analytics (wrapper seguro)
  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    // Solo registrar si Analytics está habilitado y Firebase está listo
    if (!FlavorConfig.current.enableAnalytics) return;
    if (Firebase.apps.isEmpty) return;
    
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (_) {
      // Silenciar errores de analytics para no afectar la UX
      if (kDebugMode) {
        debugPrint('⚠️ Failed to log analytics event: $name');
      }
    }
  }

  /// Registra un screen view para Analytics (útil con GoRouter)
  static Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    if (!FlavorConfig.current.enableAnalytics) return;
    if (Firebase.apps.isEmpty) return;
    
    try {
      await FirebaseAnalytics.instance.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
      );
    } catch (_) {
      if (kDebugMode) {
        debugPrint('⚠️ Failed to log screen view: $screenName');
      }
    }
  }
}
