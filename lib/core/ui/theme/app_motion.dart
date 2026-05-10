// ═══════════════════════════════════════════════════════════════
// lib/theme/app_motion.dart
// Sistema de motion coherente para toda la app
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/animation.dart';

class AppMotion {
  AppMotion._();

  // Duraciones estándar
  static const Duration fastest = Duration(milliseconds: 100); // micro-interacciones
  static const Duration fast    = Duration(milliseconds: 150); // hover, toggle
  static const Duration normal  = Duration(milliseconds: 250); // transiciones de pantalla
  static const Duration slow    = Duration(milliseconds: 400); // animaciones complejas
  static const Duration slower  = Duration(milliseconds: 600); // onboarding, hero

  // Curvas predefinidas (easing)
  static const Curve easeOutQuint = Curves.easeOutCubic;
  static const Curve easeInOutQuint = Curves.easeInOutCubic;
  static const Curve bounce = Curves.elasticOut;
  
  // Curva para señales de trading (urgente pero no agresiva)
  static const Curve signalPulse = Curves.easeOutBack;
}
