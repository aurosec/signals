// ═══════════════════════════════════════════════════════════════
// lib/bootstrap/system_config.dart
// 
// Configuración de la UI del sistema: orientación, barra de estado, etc.
// Se ejecuta ANTES de runApp para evitar flashes visuales
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SystemConfig {
  const SystemConfig._();

  /// Configura la orientación preferida de la app
  static Future<void> setOrientation() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  /// Configura el estilo de la barra de estado y navegación
  static void setSystemUiStyle({required bool isDarkMode}) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      // Barra de estado
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkMode ? Brightness.dark : Brightness.light,
      
      // Barra de navegación (Android)
      // Temporalmente usando valores estáticos si AppColors.bg no está definido aún
      systemNavigationBarColor: isDarkMode 
        ? const Color(0xFF060A10) // AppSystemColors.neutral0
        : const Color(0xFFFFFFFF), // AppSystemColors.neutral1000
      systemNavigationBarIconBrightness: isDarkMode 
        ? Brightness.light 
        : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
      
      // Barra superior (iOS)
      systemNavigationBarContrastEnforced: false,
    ));
  }

  /// Configura todo el sistema de una vez
  static Future<void> configureAll({required bool isDarkMode}) async {
    await setOrientation();
    setSystemUiStyle(isDarkMode: isDarkMode);
  }
}
