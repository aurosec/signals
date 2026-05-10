// ═══════════════════════════════════════════════════════════════
// lib/theme/app_brand.dart
//
// Capa de identidad de marca — la pieza que faltaba.
// Con esto, cambiar TODO el branding = cambiar UN objeto.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'app_colors.dart';

// ───────────────────────────────────────────────────────────────
// STRINGS DE MARCA
// ───────────────────────────────────────────────────────────────
class AppBrandStrings {
  final String appName;
  final String tagline;
  final String shortName;       // Para notificaciones, títulos cortos

  // Tier labels (white-label puede llamarlos diferente)
  final String freeTierLabel;   // "FREE" / "Básico" / "Starter"
  final String vipTierLabel;    // "VIP" / "Pro" / "Premium"
  final String eliteTierLabel;  // "ELITE" (si aplica)

  // CTAs clave (el copy de conversión puede cambiar por marca)
  final String upgradeCtaShort; // "Upgrade a VIP"
  final String upgradeCtaLong;  // "Desbloquea todas las señales premium"
  final String upgradeCtaBadge; // Texto en el badge del lock overlay

  // Legal
  final String companyName;
  final String supportEmail;
  final String privacyPolicyUrl;
  final String termsUrl;

  const AppBrandStrings({
    required this.appName,
    required this.tagline,
    required this.shortName,
    required this.freeTierLabel,
    required this.vipTierLabel,
    required this.eliteTierLabel,
    required this.upgradeCtaShort,
    required this.upgradeCtaLong,
    required this.upgradeCtaBadge,
    required this.companyName,
    required this.supportEmail,
    required this.privacyPolicyUrl,
    required this.termsUrl,
  });

  // ─── Instancia por defecto ───────────────────────────────────
  static const signalstrading = AppBrandStrings(
    appName: 'Signalstrading',
    tagline: 'Señales profesionales en tiempo real',
    shortName: 'Signals',
    freeTierLabel: 'FREE',
    vipTierLabel: 'VIP',
    eliteTierLabel: 'ELITE',
    upgradeCtaShort: 'Upgrade a VIP',
    upgradeCtaLong: 'Desbloquea todas las señales premium',
    upgradeCtaBadge: 'Solo para VIP',
    companyName: 'Signalstrading SRL',
    supportEmail: 'support@signalstrading.com',
    privacyPolicyUrl: 'https://signalstrading.com/privacy',
    termsUrl: 'https://signalstrading.com/terms',
  );
}

// ───────────────────────────────────────────────────────────────
// ASSETS DE MARCA
// ───────────────────────────────────────────────────────────────
class AppBrandAssets {
  final String logoFull;          // Logo completo (horizontal)
  final String logoMark;          // Solo el ícono/marca
  final String logoWordmark;      // Solo el texto
  final String splashBackground;  // Fondo del splash screen
  final String onboardingBg;      // Fondo del onboarding
  final String emptySignals;      // Ilustración "sin señales"
  final String lockedSignal;      // Ilustración señal bloqueada
  final String premiumBadge;      // Badge VIP/Premium decorativo

  // Animaciones Lottie
  final String tpReachedAnimation;   // Celebración cuando toca TP
  final String loadingAnimation;     // Loading skeleton alternativo
  final String signalActiveAnim;     // Pulso de señal activa

  const AppBrandAssets({
    required this.logoFull,
    required this.logoMark,
    required this.logoWordmark,
    required this.splashBackground,
    required this.onboardingBg,
    required this.emptySignals,
    required this.lockedSignal,
    required this.premiumBadge,
    required this.tpReachedAnimation,
    required this.loadingAnimation,
    required this.signalActiveAnim,
  });

  static const signalstrading = AppBrandAssets(
    logoFull: 'assets/images/logo_full.png',
    logoMark: 'assets/images/logo_mark.png',
    logoWordmark: 'assets/images/logo_wordmark.png',
    splashBackground: 'assets/images/splash_bg.png',
    onboardingBg: 'assets/images/onboarding_bg.png',
    emptySignals: 'assets/images/empty_signals.png',
    lockedSignal: 'assets/images/locked_signal.png',
    premiumBadge: 'assets/images/premium_badge.png',
    tpReachedAnimation: 'assets/lottie/tp_reached.json',
    loadingAnimation: 'assets/lottie/loading.json',
    signalActiveAnim: 'assets/lottie/signal_pulse.json',
  );
}

// ───────────────────────────────────────────────────────────────
// CONFIG DE PRODUCTO
// ───────────────────────────────────────────────────────────────
class AppBrandConfig {
  // Monetización
  final int freeSignalsLimit;       // Cuántas señales FREE puede ver sin blur
  final bool showFreeSignalTeaser;  // Mostrar TP1 visible en señales VIP (psicología)
  final bool showRoiInLockedCard;   // Mostrar "+1.8%" en señales bloqueadas (FOMO)

  // Mercados habilitados para esta marca
  final bool enableCrypto;
  final bool enableForex;
  final bool enableStocks;
  final bool enableIndices;

  // UX
  final bool enableHapticFeedback;
  final bool enableMicroAnimations;
  final bool enableCompactMode;     // "Modo rápido" para traders serios
  final bool enableDarkModeOnly;    // Algunas marcas solo dark

  // Notificaciones
  final bool enablePriceAlerts;     // "BTC está a 0.3% de tu entrada"
  final bool enableTpAlerts;
  final bool enableNewsAlerts;

  const AppBrandConfig({
    required this.freeSignalsLimit,
    required this.showFreeSignalTeaser,
    required this.showRoiInLockedCard,
    required this.enableCrypto,
    required this.enableForex,
    required this.enableStocks,
    required this.enableIndices,
    required this.enableHapticFeedback,
    required this.enableMicroAnimations,
    required this.enableCompactMode,
    required this.enableDarkModeOnly,
    required this.enablePriceAlerts,
    required this.enableTpAlerts,
    required this.enableNewsAlerts,
  });

  static const signalstrading = AppBrandConfig(
    freeSignalsLimit: 3,
    showFreeSignalTeaser: true,   // TP1 visible, TP2/3 bloqueados
    showRoiInLockedCard: true,    // "+1.8% generado" en cards bloqueadas
    enableCrypto: true,
    enableForex: true,
    enableStocks: true,
    enableIndices: true,
    enableHapticFeedback: true,
    enableMicroAnimations: true,
    enableCompactMode: true,
    enableDarkModeOnly: false,
    enablePriceAlerts: true,
    enableTpAlerts: true,
    enableNewsAlerts: true,
  );
}

// ───────────────────────────────────────────────────────────────
// APP BRAND — El objeto unificado
// ───────────────────────────────────────────────────────────────
class AppBrand {
  final String id;                  // Identificador único de la marca
  final AppBrandStrings strings;
  final AppBrandAssets assets;
  final AppBrandConfig config;

  // Colores de marca
  final Color primaryColor;
  final Color accentColor;

  const AppBrand({
    required this.id,
    required this.strings,
    required this.assets,
    required this.config,
    required this.primaryColor,
    required this.accentColor,
  });

  // ─── LA instancia de producción ──────────────────────────────
  static const current = AppBrand(
    id: 'signalstrading',
    strings: AppBrandStrings.signalstrading,
    assets: AppBrandAssets.signalstrading,
    config: AppBrandConfig.signalstrading,
    primaryColor: AppSystemColors.primary,
    accentColor: AppDomainColors.vipGold,
  );
}

// ───────────────────────────────────────────────────────────────
// THEME EXTENSION
// ───────────────────────────────────────────────────────────────
class AppBrandExtension extends ThemeExtension<AppBrandExtension> {
  final AppBrand brand;

  const AppBrandExtension(this.brand);

  @override
  AppBrandExtension copyWith({AppBrand? brand}) =>
      AppBrandExtension(brand ?? this.brand);

  @override
  AppBrandExtension lerp(ThemeExtension<AppBrandExtension>? other, double t) =>
      this; // Marca no interpola
}

// Extension de contexto
extension AppBrandAccess on BuildContext {
  AppBrand get brand =>
      Theme.of(this).extension<AppBrandExtension>()?.brand ?? AppBrand.current;

  AppBrandStrings get brandStrings => brand.strings;
  AppBrandAssets get brandAssets => brand.assets;
  AppBrandConfig get brandConfig => brand.config;
}
