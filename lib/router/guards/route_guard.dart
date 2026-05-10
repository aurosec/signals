// ═══════════════════════════════════════════════════════════════
// lib/router/guards/route_guard.dart
// 
// Interfaz base para todos los guards del sistema de enrutamiento.
// Permite componer múltiples reglas de acceso.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class RouteGuard {
  /// Retorna la ruta a la que se debe redirigir (ej. '/login')
  /// o null si se permite el acceso a la ruta original.
  String? redirect(BuildContext context, GoRouterState state, Ref ref);
}
