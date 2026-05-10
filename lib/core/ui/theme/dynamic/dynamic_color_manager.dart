// ═══════════════════════════════════════════════════════════════
// lib/theme/dynamic/dynamic_color_manager.dart
// 
// Punto de entrada principal para el módulo Dynamic Color.
// Orquesta la creación del ColorScheme y los ThemeExtensions.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';

import '../app_brand.dart';
import 'dynamic_semantic_mapper.dart';
import 'dynamic_signal_adapter.dart';

/// Resultado procesado que se inyectará en ThemeData
class DynamicThemeResult {
  final ColorScheme colorScheme;
  final Iterable<ThemeExtension<dynamic>> extensions;

  const DynamicThemeResult({
    required this.colorScheme,
    required this.extensions,
  });
}

class DynamicColorManager {
  const DynamicColorManager._();

  /// Resuelve el tema combinando: Dynamic Color (OS) + Brand + Fallback
  static DynamicThemeResult resolve({
    required BuildContext context,
    required Brightness brightness,
    required AppBrand brand,
    ColorScheme? systemColorScheme,
  }) {
    // 1. Determinar el ColorScheme base
    ColorScheme baseScheme;
    
    if (systemColorScheme != null) {
      // Usar los colores dinámicos del sistema (Android 12+) y armonizarlos
      baseScheme = systemColorScheme.copyWith(
        primary: systemColorScheme.primary,
        // Garantizamos que los colores de error tengan buen contraste
        error: brightness == Brightness.dark ? const Color(0xFFCF6679) : const Color(0xFFB00020),
      );
    } else {
      // Fallback: Generar esquema desde el color de la marca
      baseScheme = ColorScheme.fromSeed(
        seedColor: brand.primaryColor,
        brightness: brightness,
      );
    }

    // 2. Generar tokens semánticos basados en el ColorScheme final
    final semanticTokens = DynamicSemanticMapper.map(baseScheme);

    // 3. Adaptar colores de dominio (protegiendo identidades de marca)
    final signalColors = DynamicSignalAdapter.adapt(baseScheme, brightness);

    // 4. Incorporar el Brand Extension
    final brandExtension = AppBrandExtension(brand);

    return DynamicThemeResult(
      colorScheme: baseScheme,
      extensions: [
        semanticTokens,
        signalColors,
        brandExtension,
      ],
    );
  }

  /// Wrapper simplificado para envolver MaterialApp
  static Widget builder({
    required Widget Function(ColorScheme? light, ColorScheme? dark) builder,
  }) {
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return builder(lightDynamic, darkDynamic);
      },
    );
  }
}
