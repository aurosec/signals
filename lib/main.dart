// ═══════════════════════════════════════════════════════════════
// lib/main.dart
// 
// ENTRY POINT - Orquestación de inicialización
// 
// Responsabilidades:
// 1. Configurar zona de errores global
// 2. Inicializar bindings y sistema UI
// 3. Bootstrap de servicios (Firebase, etc.)
// 4. Lanzar la app con ProviderScope + Router + Theme
// 
// NO debe contener lógica de negocio ni UI compleja.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

// ───────────────────────────────────────────────────────────────
// 📦 BOOTSTRAP MODULES (Inicialización de servicios)
// ───────────────────────────────────────────────────────────────
import 'bootstrap/app_bootstrap.dart';
import 'bootstrap/error_handler.dart';
import 'bootstrap/system_config.dart';
import 'bootstrap/flavor_config.dart';

// ───────────────────────────────────────────────────────────────
// 🎨 THEME & DESIGN SYSTEM
// ───────────────────────────────────────────────────────────────
import 'core/ui/theme/app_theme.dart';
import 'core/ui/theme/app_brand.dart';
import 'core/ui/theme/dynamic/dynamic_color_manager.dart';

// ───────────────────────────────────────────────────────────────
// 🧭 ROUTING (GoRouter + Riverpod)
// ───────────────────────────────────────────────────────────────
import 'core/routing/app_router.dart';

// ───────────────────────────────────────────────────────────────
// 🎛️ STATE MANAGEMENT PROVIDERS
// ───────────────────────────────────────────────────────────────
import 'core/di/theme_providers.dart';

// ───────────────────────────────────────────────────────────────
// 🐛 DEBUG UTILITIES (solo en desarrollo)
// ───────────────────────────────────────────────────────────────
import 'features/splash/debug_banner.dart';
import 'core/services/fcm_service.dart';

// ═══════════════════════════════════════════════════════════════
// MAIN ENTRY
// ═══════════════════════════════════════════════════════════════

Future<void> main() async {
  // Ejecutar toda la inicialización dentro de una zona protegida
  await ErrorHandler.runWithGuardedZone(() async {
    // 1. Asegurar que Flutter esté listo para operaciones asíncronas
    WidgetsFlutterBinding.ensureInitialized();

    // 2. Configurar UI del sistema (orientación, barras, etc.)
    // Usamos dark por defecto ya que es el modo principal de la app
    await SystemConfig.configureAll(isDarkMode: true);

    // 3. Inicializar servicios externos (Firebase, Analytics, etc.)
    // Este paso es tolerante a fallos: la app puede continuar en modo limitado
    // Hive y Firebase son independientes → inicializar en paralelo para reducir
    // el tiempo de bloqueo del main thread (fix: Skipped 246 frames)
    await Future.wait([
      AppBootstrap.initializeLocalDatabase(),
      AppBootstrap.initializeFirebase(),
    ]);

    // 4. Configurar manejo de errores de Flutter (widgets, rendering)
    ErrorHandler.setupFlutterErrorHandler();

    // 5. Lanzar la aplicación
    runApp(
      EasyLocalization(
        supportedLocales: const [Locale('es'), Locale('en')],
        path: 'lib/l10n/translations',
        fallbackLocale: const Locale('es'),
        child: ProviderScope(
          // Observers para debugging (solo en desarrollo)
          observers: kDebugMode ? [const _RiverpodLogger()] : [],
          child: const SignaltradingApp(),
        ),
      ),
    );
  });
}

// ═══════════════════════════════════════════════════════════════
// APP ROOT WIDGET
// ═══════════════════════════════════════════════════════════════

class SignaltradingApp extends ConsumerWidget {
  const SignaltradingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Suscribirse al modo de tema (reactivo a cambios del usuario)
    final themeMode = ref.watch(themeModeProvider);
    
    // Obtener el router configurado (reactivo a estado de auth, etc.)
    final router = ref.watch(routerProvider);

    // ← NUEVO: Inicializar FCM y Deep Linking
    ref.listen(fcmServiceProvider, (previous, next) {
      if (previous == null) {
        FcmService.setRouter(router);
        next.initialize().catchError((e) {
          if (kDebugMode) debugPrint('❌ Error al inicializar FCM: $e');
        });
      }
    });

    return MaterialApp.router(
      // ── Localization ────────────────────────────────────────
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      // ── Metadata ────────────────────────────────────────────
      title: FlavorConfig.current.name,
      debugShowCheckedModeBanner: false,

      // ── Theme System ────────────────────────────────────────
      // Usamos DynamicColorManager para orquestar Material You + Brand
      theme: AppTheme.build(
        brightness: Brightness.light,
        dynamicTheme: DynamicColorManager.resolve(
          context: context,
          brightness: Brightness.light,
          brand: AppBrand.current,
        ),
      ),
      darkTheme: AppTheme.build(
        brightness: Brightness.dark,
        dynamicTheme: DynamicColorManager.resolve(
          context: context,
          brightness: Brightness.dark,
          brand: AppBrand.current,
        ),
      ),
      themeMode: themeMode, // ← Reactivo: cambia sin reiniciar la app

      // ── Navigation ──────────────────────────────────────────
      routerConfig: router,

      // ── Debug Overlay (solo en desarrollo) ──────────────────
      builder: (context, child) {
        // Envolver con banner de debug si estamos en modo desarrollo
        if (kDebugMode && FlavorConfig.current.canShowDebugTools) {
          return Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  right: 8,
                  child: const Material(
                    color: Colors.transparent,
                    child: DebugBanner(),
                  ),
                ),
              ),
              OverlayEntry(
                builder: (_) => child!,
              ),
            ],
          );
        }
        return child!;
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// RIVERPOD LOGGER (Solo en debug - para observar cambios de estado)
// ═══════════════════════════════════════════════════════════════

base class _RiverpodLogger extends ProviderObserver {
  const _RiverpodLogger();

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    // Filtrar providers muy verbosos en desarrollo
    final providerName = context.provider.runtimeType.toString();
    if (providerName.contains('StreamProvider') || 
        providerName.contains('FutureProvider')) {
      return;
    }
    
    debugPrint(
      '[Riverpod] 🔁 $providerName\n'
      '   └─ ${_formatValue(previousValue)} → ${_formatValue(newValue)}${_formatError(newValue)}',
    );
  }

  String _formatError(Object? value) {
    if (value == null) return '';
    // Si el estado tiene una propiedad 'message' (como tu AuthState.error), mostrarla
    try {
      final dynamic val = value;
      return val.message != null ? ' (Error: ${val.message})' : '';
    } catch (_) {
      return '';
    }
  }
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint(
      '\n🚨 [Riverpod ERROR] en el Provider: ${context.provider.name ?? context.provider.runtimeType}\n'
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
      'Error: $error\n'
      'Stack Trace:\n$stackTrace\n'
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n',
    );
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (kDebugMode) {
      debugPrint('[Riverpod] 🗑️ ${context.provider.runtimeType} disposed');
    }
  }

  // Helper para formatear valores en logs (evitar spam de objetos grandes)
  String _formatValue(Object? value) {
    if (value == null) return 'null';
    if (value is String) return '"$value"';
    if (value is num) return value.toString();
    if (value is bool) return value.toString();
    if (value is Enum) return value.name;
    return value.runtimeType.toString();
  }
}
