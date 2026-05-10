// ═══════════════════════════════════════════════════════════════
// lib/theme/dynamic/dynamic_semantic_mapper.dart
// 
// Mapea la paleta generada por Material You (Android 12+)
// hacia nuestros SemanticTokens para mantener la estructura Enterprise.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'dynamic_contrast_guard.dart';

class DynamicSemanticMapper {
  const DynamicSemanticMapper._();

  /// Convierte un ColorScheme de Material You en nuestros AppSemanticColors
  static AppSemanticColors map(ColorScheme systemColors) {
    final isDark = systemColors.brightness == Brightness.dark;
    
    // Extraemos colores clave del sistema
    final background = systemColors.surface;
    final surface = systemColors.surfaceContainer;
    final primary = systemColors.primary;
    
    // Aplicamos guardias de contraste para el texto
    final textPrimary = DynamicContrastGuard.ensureTextContrast(
      systemColors.onSurface, 
      background
    );
    
    final textOnPrimary = DynamicContrastGuard.ensureTextContrast(
      systemColors.onPrimary, 
      primary
    );

    // Mapeo detallado
    return AppSemanticColors(
      background: background,
      surface: surface,
      surfaceHover: systemColors.surfaceContainerHigh,
      card: systemColors.surfaceContainerLow,
      cardElevated: systemColors.surfaceContainer,
      cardBorder: systemColors.outlineVariant,
      
      textPrimary: textPrimary,
      textSecondary: systemColors.onSurfaceVariant,
      textTertiary: isDark ? AppSystemColors.neutral500 : AppSystemColors.neutral400,
      textDisabled: systemColors.onSurface.withValues(alpha: 0.38),
      textOnPrimary: textOnPrimary,
      textOnSignal: Colors.white, // Siempre blanco para legibilidad sobre verde/rojo puro
      
      actionPrimary: primary,
      actionPrimaryHover: DynamicContrastGuard.ensureAccentVisibility(
        primary.withValues(alpha: 0.8), 
        background
      ),
      actionPrimaryDisabled: systemColors.onSurface.withValues(alpha: 0.12),
      
      // Dominio: Los dejamos fijos o se adaptan en DynamicSignalAdapter
      signalBuy: AppDomainColors.buy,
      signalBuyHover: AppDomainColors.buyHover,
      signalBuyDim: AppDomainColors.buyDim,
      signalSell: AppDomainColors.sell,
      signalSellHover: AppDomainColors.sellHover,
      signalSellDim: AppDomainColors.sellDim,
      signalPending: AppDomainColors.pending,
      
      statusSuccess: AppSystemColors.success,
      statusError: systemColors.error,
      statusWarning: AppSystemColors.warning,
      statusInfo: AppSystemColors.info,
      
      borderSubtle: systemColors.surfaceContainerHighest,
      borderMid: systemColors.outlineVariant,
      borderStrong: systemColors.outline,
      
      glassOverlay: background.withValues(alpha: 0.7),
      glassBorder: systemColors.outlineVariant.withValues(alpha: 0.5),
      
      gradientHeroStart: systemColors.primaryContainer,
      gradientHeroMid: background,
      gradientHeroEnd: systemColors.surfaceContainerLow,
    );
  }
}
