// ═══════════════════════════════════════════════════════════════
// lib/theme/app_shadows.dart
//
// Sombras con jerarquía visual real.
// Úsalas para separar capas, no para decorar.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  // Card base — separación sutil del fondo
  static const card = [
    BoxShadow(
      color: Color(0x40000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  // Hero card — profundidad marcada
  static const hero = [
    BoxShadow(
      color: Color(0x60000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x200EA5E9), // resplandor azul sutil
      blurRadius: 32,
      offset: Offset(0, 4),
    ),
  ];

  // Botón VIP — resplandor dorado
  static const vipButton = [
    BoxShadow(
      color: Color(0x40F59E0B),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  // Card elevada (hover state)
  static const elevated = [
    BoxShadow(
      color: Color(0x50000000),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
  ];
}
