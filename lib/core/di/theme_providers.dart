// ═══════════════════════════════════════════════════════════════
// lib/core/providers/theme_mode_provider.dart
// 
// Provider reactivo para gestionar el modo de tema (dark/light/system)
// Persiste la preferencia del usuario en SharedPreferences
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Clave para almacenar la preferencia de tema en SharedPreferences
const _themeModeKey = 'user_theme_mode';

/// Provider que expone el ThemeMode actual y permite cambiarlo
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(() {
  return ThemeModeNotifier();
});

/// Notifier que gestiona el estado del tema con persistencia
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadPreference();
    return ThemeMode.system;
  }

  /// Carga la preferencia guardada del usuario (o usa system por defecto)
  Future<void> _loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeModeKey);
      
      if (saved != null) {
        final mode = ThemeMode.values.firstWhere(
          (m) => m.name == saved,
          orElse: () => ThemeMode.system,
        );
        state = mode;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ Failed to load theme preference: $e');
      }
    }
  }

  /// Cambia el tema y persiste la preferencia
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeModeKey, mode.name);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ Failed to save theme preference: $e');
      }
    }
  }

  /// Toggle rápido entre dark y light
  Future<void> toggleDarkMode() async {
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newMode);
  }

  /// Helper: ¿El tema actual es oscuro?
  bool get isDarkMode {
    if (state == ThemeMode.system) {
      return PlatformDispatcher.instance.platformBrightness == Brightness.dark;
    }
    return state == ThemeMode.dark;
  }
}

/// Provider derivado: expone si el tema efectivo es oscuro
final isDarkModeProvider = Provider<bool>((ref) {
  final mode = ref.watch(themeModeProvider);
  if (mode == ThemeMode.system) {
    return PlatformDispatcher.instance.platformBrightness == Brightness.dark;
  }
  return mode == ThemeMode.dark;
});
