// ═══════════════════════════════════════════════════════════════
// lib/theme/modules/navigation_theme.dart
// Navegación Material 3: NavigationBar
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_colors.dart';

class AppNavigationTheme {
  static NavigationBarThemeData navigationBar({
    required ColorScheme colors,
  }) {
    return NavigationBarThemeData(
      height: 64,
      elevation: 0,
      backgroundColor: colors.surface,
      indicatorColor: AppDomainColors.buyDim,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? colors.primary : AppSystemColors.neutral600,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: isSelected ? colors.primary : AppSystemColors.neutral600,
        );
      }),
    );
  }

  // AppBar con blur opcional y gradiente sutil
  static AppBarTheme appBar({
    required ColorScheme colors,
    bool withBlur = true,
  }) {
    return AppBarTheme(
      backgroundColor: withBlur 
        ? colors.surface.withValues(alpha: 0.85) 
        : colors.surface,
      foregroundColor: AppSystemColors.neutral800,
      elevation: 0,
      scrolledUnderElevation: withBlur ? 0 : 1,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppSystemColors.neutral800,
        letterSpacing: -0.3,
      ),
      iconTheme: const IconThemeData(
        color: AppSystemColors.neutral700,
        size: 24,
      ),
      // Efecto blur opcional (requiere BackdropFilter en el Scaffold)
      systemOverlayStyle: SystemUiOverlayStyle.light,
    );
  }
}
