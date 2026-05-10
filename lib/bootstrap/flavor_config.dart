// ═══════════════════════════════════════════════════════════════
// lib/bootstrap/flavor_config.dart
// 
// Soporte para múltiples entornos: dev, staging, production
// Uso: flutter run --flavor dev --target lib/main_dev.dart
// ═══════════════════════════════════════════════════════════════


/// Entornos soportados por la aplicación
enum AppFlavor {
  dev,      // Desarrollo local, Firebase emulado o proyecto separado
  staging,  // Pre-producción, datos reales pero sin impacto financiero
  prod,     // Producción real, todos los servicios activos
}

/// Configuración centralizada por entorno
class FlavorConfig {
  final AppFlavor flavor;
  final String name;
  final String apiBaseUrl;
  final bool enableAnalytics;
  final bool enableCrashReporting;
  final bool enableDebugTools;

  const FlavorConfig._({
    required this.flavor,
    required this.name,
    required this.apiBaseUrl,
    required this.enableAnalytics,
    required this.enableCrashReporting,
    required this.enableDebugTools,
  });

  /// Configuración por defecto (se usa si no se especifica flavor)
  static const defaultConfig = FlavorConfig._(
    flavor: AppFlavor.dev,
    name: 'Signalstrading Dev',
    apiBaseUrl: 'https://api-dev.signalstrading.com',
    enableAnalytics: false,
    enableCrashReporting: false,
    enableDebugTools: true,
  );

  /// Factory que determina la configuración según el flavor actual
  static FlavorConfig get current {
    // Determinar flavor desde variables de compilación o fallback a dev
    final flavorString = const String.fromEnvironment('FLAVOR', defaultValue: 'dev');
    
    return _configs[AppFlavor.values.firstWhere(
      (f) => f.name == flavorString,
      orElse: () => AppFlavor.dev,
    )] ?? defaultConfig;
  }

  /// Mapa de configuraciones por flavor
  static const Map<AppFlavor, FlavorConfig> _configs = {
    AppFlavor.dev: FlavorConfig._(
      flavor: AppFlavor.dev,
      name: 'Signalstrading Dev',
      apiBaseUrl: 'https://api-dev.signalstrading.com',
      enableAnalytics: false,
      enableCrashReporting: false,
      enableDebugTools: true,
    ),
    AppFlavor.staging: FlavorConfig._(
      flavor: AppFlavor.staging,
      name: 'Signalstrading Staging',
      apiBaseUrl: 'https://api-staging.signalstrading.com',
      enableAnalytics: true,
      enableCrashReporting: true,
      enableDebugTools: true,
    ),
    AppFlavor.prod: FlavorConfig._(
      flavor: AppFlavor.prod,
      name: 'Signalstrading',
      apiBaseUrl: 'https://api.signalstrading.com',
      enableAnalytics: true,
      enableCrashReporting: true,
      enableDebugTools: false,
    ),
  };

  /// Helper: ¿Estamos en producción real?
  bool get isProduction => flavor == AppFlavor.prod;
  
  /// Helper: ¿Podemos mostrar herramientas de debug?
  bool get canShowDebugTools => enableDebugTools && !isProduction;
}

/// Extension para acceso rápido desde cualquier contexto
extension FlavorAccess on Object {
  FlavorConfig get flavor => FlavorConfig.current;
}
