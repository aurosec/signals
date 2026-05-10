// ═══════════════════════════════════════════════════════════════
// lib/theme/app_theme.dart
// 
// Orquestador principal del sistema de diseño.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_brand.dart';
import 'app_colors.dart';
import 'dynamic/dynamic_color_manager.dart';
import 'extensions/signal_colors.dart';
import 'modules/button_theme.dart';
import 'modules/navigation_theme.dart';

class AppTheme {
  const AppTheme._();

  /// Crea un ThemeData completo inyectando el resultado de DynamicColorManager
  static ThemeData build({
    required Brightness brightness,
    required DynamicThemeResult dynamicTheme,
  }) {
    final colors = dynamicTheme.colorScheme;
    
    // El DynamicColorManager ya debe proveer los extensions necesarios
    // Si no están, es un error de configuración
    final semantic = dynamicTheme.extensions.whereType<AppSemanticColors>().first;
    final signals = dynamicTheme.extensions.whereType<SignalColors>().first;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colors,
      
      // ─── Tipografía ────────────────────────────────────────────────
      textTheme: GoogleFonts.interTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ),
      
      // ─── Fondos y Superficies ──────────────────────────────────────
      scaffoldBackgroundColor: semantic.background,
      cardColor: semantic.card,
      canvasColor: semantic.surface,
      dialogTheme: DialogThemeData(backgroundColor: semantic.cardElevated),

      // ─── Densidad Visual ───────────────────────────────────────────
      // Vital para apps de trading: mostrar más data en menos espacio
      visualDensity: VisualDensity.compact,

      // ─── Módulos de Componentes ────────────────────────────────────
      elevatedButtonTheme: AppButtonTheme.elevated(colors: colors, signals: signals),
      outlinedButtonTheme: AppButtonTheme.outlined(colors: colors, signals: signals),
      navigationBarTheme: AppNavigationTheme.navigationBar(colors: colors),
      appBarTheme: AppNavigationTheme.appBar(colors: colors),

      // ─── UI Interactions ───────────────────────────────────────────
      splashFactory: InkSparkle.splashFactory, // Efecto ripple premium
      highlightColor: semantic.actionPrimary.withValues(alpha: 0.1),

      // ─── Extensiones Semánticas ────────────────────────────────────
      extensions: dynamicTheme.extensions,
    );
  }

  // ─── Helpers Estáticos Compatibles con el código viejo ───────────
  // Si en main.dart se usaba `AppTheme.dark`, esto evita que crashee
  // mientras migramos a usar el builder dinámico.
  
  static ThemeData get dark {
    final result = DynamicColorManager.resolve(
      context: null as dynamic, // dummy para fallback estático
      brightness: Brightness.dark,
      brand: AppBrand.current,
    );
    return build(brightness: Brightness.dark, dynamicTheme: result);
  }

  static ThemeData get light {
    final result = DynamicColorManager.resolve(
      context: null as dynamic,
      brightness: Brightness.light,
      brand: AppBrand.current,
    );
    return build(brightness: Brightness.light, dynamicTheme: result);
  }
}