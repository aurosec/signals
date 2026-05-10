// ═══════════════════════════════════════════════════════════════
// lib/router/guards/auth_guard.dart
// 
// Protege rutas que requieren estar logueado, y previene que 
// usuarios logueados accedan a login/register.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'route_guard.dart';
import '../names.dart';
import '../../features/auth/di/auth_providers.dart';

class AuthGuard implements RouteGuard {
  const AuthGuard();

  @override
  String? redirect(BuildContext context, GoRouterState state, Ref ref) {
    // Leemos el estado actual del AsyncValue
    final authState = ref.read(authStateChangesProvider);

    final isGoingToAuth = state.matchedLocation == RoutePaths.login ||
        state.matchedLocation == RoutePaths.register ||
        state.matchedLocation == RoutePaths.forgotPassword;
    final isGoingToSplash = state.matchedLocation == RoutePaths.splash;

    // CASO 1: Cargando inicial. 
    // Si está cargando Y no tiene datos aún (es el arranque), nos quedamos en Splash.
    if (authState.isLoading && authState.value == null) {
      return isGoingToSplash ? null : RoutePaths.splash;
    }

    // CASO 2: Ya tenemos una respuesta (un usuario o null)
    final user = authState.value;
    final isAuthenticated = user != null;

    if (isAuthenticated) {
      // Si está logueado e intenta ir a Login o Splash, directo a Signals
      if (isGoingToAuth || isGoingToSplash) return RoutePaths.signals;
      // Si va a cualquier otra ruta privada, lo dejamos pasar
      return null;
    } else {
      // Si NO está logueado y NO está en una ruta de Auth, mandarlo a Login
      if (!isGoingToAuth) return RoutePaths.login;
      // Si ya está en Login, lo dejamos ahí
      return null;
    }
  }
}
