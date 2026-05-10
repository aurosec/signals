// ═══════════════════════════════════════════════════════════════
// lib/router/guards/subscription_guard.dart
// 
// Protege rutas premium (VIP) basándose en el nivel del usuario.
// Útil si hay pantallas EXCLUSIVAS para VIP (ej. academia avanzada).
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'route_guard.dart';
import '../names.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/states/auth_state.dart';

class SubscriptionGuard implements RouteGuard {
  const SubscriptionGuard();

  @override
  String? redirect(BuildContext context, GoRouterState state, Ref ref) {
    final authState = ref.read(authControllerProvider);
    
    return authState.whenOrNull(
      authenticated: (user) {
        final isVip = user.isVip; 
        if (!isVip) {
          return RoutePaths.paywall;
        }
        return null; // Es VIP, permitir acceso
      },
    ) ?? RoutePaths.login;
  }
}
