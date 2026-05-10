// ═══════════════════════════════════════════════════════════════
// lib/theme/modules/button_theme.dart
// Tema de botones con estados dinámicos
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_colors.dart';
import '../extensions/signal_colors.dart';

class AppButtonTheme {
  static ElevatedButtonThemeData elevated({
    required ColorScheme colors,
    required SignalColors signals,
  }) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        // ─── Estados dinámicos con MaterialStateProperty ───────
      ).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppSystemColors.primaryDisabled;
          }
          if (states.contains(WidgetState.pressed)) {
            return AppSystemColors.primaryPressed;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppSystemColors.primaryHover;
          }
          return AppSystemColors.primary;
        }),
        foregroundColor: WidgetStateProperty.all(AppSystemColors.white),
      ),
    );
  }

  static OutlinedButtonThemeData outlined({
    required ColorScheme colors,
    required SignalColors signals,
  }) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ).copyWith(
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return const BorderSide(color: AppSystemColors.primaryHover, width: 1.5);
          }
          return const BorderSide(color: AppSystemColors.primary, width: 1);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppSystemColors.neutral500;
          }
          return AppSystemColors.primary;
        }),
      ),
    );
  }

  // ─── Botones de señal (BUY/SELL) con lógica de dominio ───────
  static ButtonStyle signalButton({
    required bool isBuy,
    SignalColors? signals,
  }) {
    final s = signals ?? SignalColors.dark;
    final baseColor = isBuy ? s.buy : s.sell;
    final hoverColor = isBuy ? s.buyHover : s.sellHover;
    final pressedColor = isBuy 
      ? Color.lerp(s.buy, AppSystemColors.neutral900, 0.3)! 
      : Color.lerp(s.sell, AppSystemColors.neutral900, 0.3)!;

    return ElevatedButton.styleFrom(
      backgroundColor: baseColor,
      foregroundColor: AppSystemColors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
    ).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) return pressedColor;
        if (states.contains(WidgetState.hovered)) return hoverColor;
        return baseColor;
      })
    );
  }
}
