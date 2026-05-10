// ═══════════════════════════════════════════════════════════════
// lib/theme/dynamic/dynamic_signal_adapter.dart
// 
// Protege los colores de dominio (Buy = Verde, Sell = Rojo)
// de ser sobrescritos drásticamente por el tema dinámico del OS.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../extensions/signal_colors.dart';

class DynamicSignalAdapter {
  const DynamicSignalAdapter._();

  /// Genera SignalColors adaptados pero protegidos.
  /// No queremos que "Buy" se vuelva azul solo porque el wallpaper del usuario es azul.
  static SignalColors adapt(ColorScheme systemColors, Brightness brightness) {
    final baseSignals = brightness == Brightness.dark 
      ? SignalColors.dark 
      : SignalColors.light;

    // Solo mezclamos sutilmente (15%) el color primario del sistema con los 
    // colores de dominio para que combinen sin perder su identidad (Verde/Rojo).
    
    return baseSignals.copyWith(
      buy: _blendSafely(baseSignals.buy, systemColors.primary, 0.15),
      sell: _blendSafely(baseSignals.sell, systemColors.primary, 0.15),
      // El fondo de las tarjetas (dim) puede tener más influencia del sistema
      buyDim: _blendSafely(baseSignals.buyDim, systemColors.primaryContainer, 0.3),
      sellDim: _blendSafely(baseSignals.sellDim, systemColors.primaryContainer, 0.3),
      // Pendiente/VIP pueden mezclarse un poco más
      pending: _blendSafely(baseSignals.pending, systemColors.tertiary, 0.2),
      vipGold: _blendSafely(baseSignals.vipGold, systemColors.tertiary, 0.2),
    );
  }

  /// Mezcla color base con el color dinámico, manteniendo el hue original dominante
  static Color _blendSafely(Color base, Color dynamicAccent, double factor) {
    // Si el factor es 0, usar la base original intacta
    if (factor <= 0) return base;
    
    return Color.lerp(base, dynamicAccent, factor)!;
  }
}
