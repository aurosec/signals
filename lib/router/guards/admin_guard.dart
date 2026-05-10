// lib/router/guards/admin_guard.dart
//
// Guard para rutas de administración.
// Sigue EXACTAMENTE el mismo patrón que AuthGuard y SubscriptionGuard.
// No reimplementa la seguridad — eso lo hace el AdminGuard de NestJS.
// Este guard solo protege la UX: evita que un usuario normal vea un 403.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'route_guard.dart';
import '../names.dart';
import '../../features/auth/di/auth_providers.dart';

class AdminRouteGuard implements RouteGuard {
  const AdminRouteGuard();

  @override
  String? redirect(BuildContext context, GoRouterState state, Ref ref) {
    // Usamos authStateChangesProvider igual que AuthGuard.
    // Si no hay usuario → splash o login (AuthGuard ya lo maneja antes).
    // Si hay usuario → verificamos isAdmin.
    final authState = ref.read(authStateChangesProvider);

    // Si está cargando, dejarlo pasar — AuthGuard ya maneja este caso
    if (authState.isLoading) return null;

    final user = authState.value;

    // Sin usuario — AuthGuard redirige a login antes de llegar aquí
    if (user == null) return RoutePaths.login;

    // Con usuario — verificar rol admin
    // UserEntity.isAdmin usa: role == UserRole.admin
    if (!user.isAdmin) {
      // Redirigir silenciosamente a signals, no a un 403
      return RoutePaths.signals;
    }

    // Es admin → permitir acceso
    return null;
  }
}