// ═══════════════════════════════════════════════════════════════
// lib/theme/app_spacing.dart
//
// Sistema de espaciado. Evita números mágicos en la UI.
// Patrón: 4 / 8 / 12 / 16 / 20 / 24 / 32 / 48
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

class AppSpacing {
  AppSpacing._();

  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double base= 16;
  static const double lg  = 20;
  static const double xl  = 24;
  static const double xxl = 32;
  static const double xxxl= 48;

  // SizedBox helpers
  static const hXs   = SizedBox(width: xs);
  static const hSm   = SizedBox(width: sm);
  static const hMd   = SizedBox(width: md);
  static const hBase = SizedBox(width: base);
  static const hLg   = SizedBox(width: lg);

  static const vXs   = SizedBox(height: xs);
  static const vSm   = SizedBox(height: sm);
  static const vMd   = SizedBox(height: md);
  static const vBase = SizedBox(height: base);
  static const vLg   = SizedBox(height: lg);
  static const vXl   = SizedBox(height: xl);
  static const vXxl  = SizedBox(height: xxl);

  // EdgeInsets helpers
  static const all4  = EdgeInsets.all(xs);
  static const all8  = EdgeInsets.all(sm);
  static const all12 = EdgeInsets.all(md);
  static const all16 = EdgeInsets.all(base);
  static const all20 = EdgeInsets.all(lg);

  static const h16   = EdgeInsets.symmetric(horizontal: base);
  static const h20   = EdgeInsets.symmetric(horizontal: lg);
  static const v8    = EdgeInsets.symmetric(vertical: sm);
  static const v12   = EdgeInsets.symmetric(vertical: md);

  // Padding estándar de página
  static const page  = EdgeInsets.symmetric(horizontal: base, vertical: base);
}
