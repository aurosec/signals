// ═══════════════════════════════════════════════════════════════
// lib/theme/dynamic/dynamic_contrast_guard.dart
// 
// Garantiza que los colores dinámicos mantengan contraste legible
// basándose en WCAG (Web Content Accessibility Guidelines).
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

class DynamicContrastGuard {
  const DynamicContrastGuard._();

  /// Asegura que el color de texto tenga suficiente contraste contra el fondo.
  /// Si no lo tiene, devuelve blanco o negro dependiendo del fondo.
  static Color ensureTextContrast(Color text, Color background) {
    if (_calculateContrastRatio(text, background) >= 4.5) {
      return text;
    }
    
    // Si no hay suficiente contraste, forzar blanco o negro
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark 
      ? Colors.white 
      : Colors.black;
  }

  /// Ajusta un color de acento para que resalte sobre un fondo sin perder su matiz.
  static Color ensureAccentVisibility(Color accent, Color background) {
    final contrast = _calculateContrastRatio(accent, background);
    if (contrast >= 3.0) return accent; // 3.0 es aceptable para UI elements grandes

    // Si el fondo es oscuro y el acento es muy oscuro, aclarar el acento
    final isBgDark = ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
    
    // Convertimos a HSL para cambiar la luminosidad sin afectar el color (hue)
    final hslAccent = HSLColor.fromColor(accent);
    
    if (isBgDark) {
      // Necesitamos un acento más claro (luminosidad más alta)
      return hslAccent.withLightness((hslAccent.lightness + 0.3).clamp(0.0, 1.0)).toColor();
    } else {
      // Necesitamos un acento más oscuro (luminosidad más baja)
      return hslAccent.withLightness((hslAccent.lightness - 0.3).clamp(0.0, 1.0)).toColor();
    }
  }

  /// Calcula el ratio de contraste entre dos colores (1.0 a 21.0)
  static double _calculateContrastRatio(Color c1, Color c2) {
    final l1 = c1.computeLuminance();
    final l2 = c2.computeLuminance();
    
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    
    return (lighter + 0.05) / (darker + 0.05);
  }
}
