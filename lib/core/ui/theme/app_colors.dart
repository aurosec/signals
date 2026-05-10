// ═══════════════════════════════════════════════════════════════
// lib/theme/app_colors.dart
// 
// Sistema de color semántico para Signalstrading.
// Arquitectura: Domain Colors → Semantic Tokens → Theme Extensions
// Nunca usar hex sueltos en la UI.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'dart:math';

// ───────────────────────────────────────────────────────────────
// 1. DOMAIN COLORS (Colores del dominio Trading)
//    Representan conceptos del negocio. NO cambian con el tema.
// ───────────────────────────────────────────────────────────────
class AppDomainColors {
  AppDomainColors._();

  // Señales de trading
  static const buy          = Color(0xFF10B981); // Emerald-500
  static const buyHover     = Color(0xFF34D399); // Emerald-400
  static const buyPressed   = Color(0xFF059669); // Emerald-600
  static const buyDim       = Color(0x1A10B981); // 10% opacity
  static const buyBorder    = Color(0x4D10B981); // 30% opacity

  static const sell         = Color(0xFFF43F5E); // Rose-500
  static const sellHover    = Color(0xFFFB7185); // Rose-400
  static const sellPressed  = Color(0xFFE11D48); // Rose-600
  static const sellDim      = Color(0x1AF43F5E);
  static const sellBorder   = Color(0x4DF43F5E);

  static const pending      = Color(0xFFF59E0B); // Amber-500
  static const pendingHover = Color(0xFFFBBF24); // Amber-400
  static const pendingDim   = Color(0x1AF59E0B);

  // Categorías de mercado (dominio puro)
  static const crypto       = Color(0xFFF7921A);
  static const forex        = Color(0xFF0EA5E9);
  static const stocks       = Color(0xFF4D9FEF);
  static const indices      = Color(0xFF8B5CF6);

  // VIP / Premium
  static const vipGold      = Color(0xFFF59E0B);
  static const vipGoldDim   = Color(0x1AF59E0B);
  static const vipGoldBorder= Color(0x4DF59E0B);
}

// ───────────────────────────────────────────────────────────────
// 2. SYSTEM COLORS (Colores de interfaz - independientes del dominio)
//    Representan estados del sistema. Pueden adaptarse por tema.
// ───────────────────────────────────────────────────────────────
class AppSystemColors {
  AppSystemColors._();

  // Estados de acción
  static const success        = Color(0xFF22C55E); // Green-500 (genérico)
  static const successHover   = Color(0xFF4ADE80);
  static const error          = Color(0xFFEF4444); // Red-500 (genérico)
  static const errorHover     = Color(0xFFF87171);
  static const warning        = Color(0xFFF59E0B);
  static const info           = Color(0xFF38BDF8);

  // Acciones primarias (branding)
  static const primary        = Color(0xFF0EA5E9); // Sky-500
  static const primaryHover   = Color(0xFF38BDF8);
  static const primaryPressed = Color(0xFF0284C7);
  static const primaryDisabled= Color(0xFF64748B);

  // Neutros de interfaz
  static const neutral0   = Color(0xFF060A10); // bg más profundo
  static const neutral50  = Color(0xFF080D16);
  static const neutral100 = Color(0xFF0B1623);
  static const neutral200 = Color(0xFF0E1D2E);
  static const neutral300 = Color(0xFF111E30);
  static const neutral400 = Color(0xFF1A2D45);
  static const neutral500 = Color(0xFF2A3F58);
  static const neutral600 = Color(0xFF4A6080);
  static const neutral700 = Color(0xFF8AABCC);
  static const neutral800 = Color(0xFFD4E8FF);
  static const neutral900 = Color(0xFFF0F9FF);
  static const neutral1000= Color(0xFFFFFFFF);

  // Utilidades
  static const transparent = Color(0x00000000);
  static const white       = Color(0xFFFFFFFF);
  static const black       = Color(0xFF000000);
}

// ───────────────────────────────────────────────────────────────
// 3. SEMANTIC TOKENS (Capa intermedia - mapeo contextual)
//    Esta es la capa que usa tu UI. Permite theming dinámico.
// ───────────────────────────────────────────────────────────────
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color background;
  final Color surface;
  final Color surfaceHover;
  final Color card;
  final Color cardElevated;
  final Color cardBorder;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textOnPrimary;
  final Color textOnSignal;

  final Color actionPrimary;
  final Color actionPrimaryHover;
  final Color actionPrimaryDisabled;

  final Color signalBuy;
  final Color signalBuyHover;
  final Color signalBuyDim;
  final Color signalSell;
  final Color signalSellHover;
  final Color signalSellDim;
  final Color signalPending;

  final Color statusSuccess;
  final Color statusError;
  final Color statusWarning;
  final Color statusInfo;

  final Color borderSubtle;
  final Color borderMid;
  final Color borderStrong;

  final Color glassOverlay;
  final Color glassBorder;

  final Color gradientHeroStart;
  final Color gradientHeroMid;
  final Color gradientHeroEnd;

  const AppSemanticColors({
    required this.background,
    required this.surface,
    required this.surfaceHover,
    required this.card,
    required this.cardElevated,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textOnPrimary,
    required this.textOnSignal,
    required this.actionPrimary,
    required this.actionPrimaryHover,
    required this.actionPrimaryDisabled,
    required this.signalBuy,
    required this.signalBuyHover,
    required this.signalBuyDim,
    required this.signalSell,
    required this.signalSellHover,
    required this.signalSellDim,
    required this.signalPending,
    required this.statusSuccess,
    required this.statusError,
    required this.statusWarning,
    required this.statusInfo,
    required this.borderSubtle,
    required this.borderMid,
    required this.borderStrong,
    required this.glassOverlay,
    required this.glassBorder,
    required this.gradientHeroStart,
    required this.gradientHeroMid,
    required this.gradientHeroEnd,
  });

  // ─── Dark Theme (default) ─────────────────────────────────────
  static const dark = AppSemanticColors(
    background: AppSystemColors.neutral0,
    surface: AppSystemColors.neutral50,
    surfaceHover: AppSystemColors.neutral100,
    card: AppSystemColors.neutral100,
    cardElevated: AppSystemColors.neutral200,
    cardBorder: AppSystemColors.neutral400,

    textPrimary: AppSystemColors.neutral800,
    textSecondary: AppSystemColors.neutral700,
    textTertiary: AppSystemColors.neutral600,
    textDisabled: AppSystemColors.neutral500,
    textOnPrimary: AppSystemColors.white,
    textOnSignal: AppSystemColors.white,

    actionPrimary: AppSystemColors.primary,
    actionPrimaryHover: AppSystemColors.primaryHover,
    actionPrimaryDisabled: AppSystemColors.primaryDisabled,

    signalBuy: AppDomainColors.buy,
    signalBuyHover: AppDomainColors.buyHover,
    signalBuyDim: AppDomainColors.buyDim,
    signalSell: AppDomainColors.sell,
    signalSellHover: AppDomainColors.sellHover,
    signalSellDim: AppDomainColors.sellDim,
    signalPending: AppDomainColors.pending,

    statusSuccess: AppSystemColors.success,
    statusError: AppSystemColors.error,
    statusWarning: AppSystemColors.warning,
    statusInfo: AppSystemColors.info,

    borderSubtle: AppSystemColors.neutral300,
    borderMid: AppSystemColors.neutral400,
    borderStrong: AppSystemColors.neutral500,

    glassOverlay: Color(0xB3060A10),
    glassBorder: Color(0x1AFFFFFF),

    gradientHeroStart: Color(0xFF0B2447),
    gradientHeroMid: Color(0xFF0A1929),
    gradientHeroEnd: Color(0xFF071520),
  );

  // ─── Light Theme (ejemplo escalable) ──────────────────────────
  static const light = AppSemanticColors(
    background: AppSystemColors.neutral1000,
    surface: AppSystemColors.neutral900,
    surfaceHover: AppSystemColors.neutral800,
    card: AppSystemColors.white,
    cardElevated: AppSystemColors.neutral900,
    cardBorder: AppSystemColors.neutral700,

    textPrimary: AppSystemColors.neutral0,
    textSecondary: AppSystemColors.neutral500,
    textTertiary: AppSystemColors.neutral600,
    textDisabled: AppSystemColors.neutral400,
    textOnPrimary: AppSystemColors.white,
    textOnSignal: AppSystemColors.white,

    actionPrimary: AppSystemColors.primary,
    actionPrimaryHover: AppSystemColors.primaryHover,
    actionPrimaryDisabled: AppSystemColors.primaryDisabled,

    signalBuy: AppDomainColors.buy,
    signalBuyHover: AppDomainColors.buyHover,
    signalBuyDim: Color(0x2610B981), // más visible en light
    signalSell: AppDomainColors.sell,
    signalSellHover: AppDomainColors.sellHover,
    signalSellDim: Color(0x26F43F5E),
    signalPending: AppDomainColors.pending,

    statusSuccess: AppSystemColors.success,
    statusError: AppSystemColors.error,
    statusWarning: AppSystemColors.warning,
    statusInfo: AppSystemColors.info,

    borderSubtle: AppSystemColors.neutral700,
    borderMid: AppSystemColors.neutral600,
    borderStrong: AppSystemColors.neutral500,

    glassOverlay: Color(0xB3FFFFFF),
    glassBorder: Color(0x1A060A10),

    gradientHeroStart: Color(0xFFE0F2FE),
    gradientHeroMid: Color(0xFFBAE6FD),
    gradientHeroEnd: Color(0xFF7DD3FC),
  );

  @override
  AppSemanticColors copyWith() => this;

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) => this;

  // ─── Utilidades ───────────────────────────────────────────────
  
  /// Calcula contraste WCAG AA/AAA contra el fondo
  double contrastRatio(Color foreground) {
    return _calculateContrast(foreground, background);
  }

  /// Verifica si un color cumple WCAG AA (4.5:1 para texto normal)
  bool isWcagAACompliant(Color foreground) {
    return contrastRatio(foreground) >= 4.5;
  }

  /// Crea una variante con opacidad dinámica del color base
  Color withOpacity(Color base, double opacity) {
    assert(opacity >= 0.0 && opacity <= 1.0);
    return base.withValues(alpha: opacity);
  }

  // Cálculo interno de contraste (luminancia relativa)
  static double _calculateContrast(Color c1, Color c2) {
    final l1 = _relativeLuminance(c1);
    final l2 = _relativeLuminance(c2);
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static double _relativeLuminance(Color c) {
    double channel(double v) {
      return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
    }
    final r = channel(c.r);
    final g = channel(c.g);
    final b = channel(c.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }
}

// ───────────────────────────────────────────────────────────────
// 4. THEME EXTENSION (Integración con Flutter)
// ───────────────────────────────────────────────────────────────
extension AppThemeExtension on ThemeData {
  AppSemanticColors get semantic => 
    (extension<AppSemanticColors>() ?? AppSemanticColors.dark);
}

// ───────────────────────────────────────────────────────────────
// 5. BACKWARD COMPATIBILITY (Aliases para migración gradual)
// ───────────────────────────────────────────────────────────────
@Deprecated('Usa Theme.of(context).semantic en su lugar')
class AppColors {
  AppColors._();

  // Fondos
  static const bg = AppSystemColors.neutral0;
  static const surface = AppSystemColors.neutral50;
  static const card = AppSystemColors.neutral100;
  static const cardElevated = AppSystemColors.neutral200;

  // Texto
  static const textPrimary = AppSystemColors.neutral800;
  static const textSecondary = AppSystemColors.neutral700;
  static const textTertiary = AppSystemColors.neutral600;

  // Señales (ahora mapeadas correctamente)
  static const buy = AppDomainColors.buy;
  static const sell = AppDomainColors.sell;
  static const pending = AppDomainColors.pending;

  // Acciones
  static const primary = AppSystemColors.primary;

  // ⚠️ Estos aliases mantienen compatibilidad pero con advertencia:
  @Deprecated('buy ≠ success. Usa semantic.statusSuccess para estados genéricos')
  static const success = AppDomainColors.buy;
  
  @Deprecated('sell ≠ error. Usa semantic.statusError para estados genéricos')
  static const error = AppDomainColors.sell;

  // Glassmorphism
  static const glassOverlay = Color(0xB3060A10);
  static const glassBorder = Color(0x1AFFFFFF);

  // Gold colors for VIP
  static const gold = AppDomainColors.vipGold;
  static const goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status colors aliases
  static const warning = AppSystemColors.warning;
  static const background = AppSystemColors.neutral0;
}