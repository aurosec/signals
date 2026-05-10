// ═══════════════════════════════════════════════════════════════
// lib/core/routing/app_router.dart
// 
// Orquestador principal del sistema de enrutamiento modular.
// Combina GoRouter, Riverpod y Guards.
// ═══════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/di/auth_providers.dart';
import '../../features/news/presentation/pages/economic_calendar_page.dart';

import '../../router/names.dart';
import '../../router/guards/auth_guard.dart';
import '../../router/routes/auth_routes.dart';
import '../../router/routes/main_shell.dart';
import '../ui/transitions/page_transitions.dart';

// Provider principal del Router
final routerProvider = Provider<GoRouter>((ref) {
  // Creamos un notificador que el Router escuchará
  final refreshNotifier = _RouterRefreshNotifier();
  
  // Escuchamos el provider de auth. Cada vez que cambie (Data, Loading, Error),
  // notificamos al Router para que ejecute el 'redirect'.
  ref.listen(authStateChangesProvider, (previous, next) => refreshNotifier.refresh());

  return GoRouter(
    initialLocation: RoutePaths.splash,
    
    // Usamos nuestro notificador vinculado a Riverpod
    refreshListenable: refreshNotifier,
    
    // Logs útiles en desarrollo
    debugLogDiagnostics: true,

    // ── Guard Global (Interceptor) ──────────────────────────────
    redirect: (context, state) {
      const authGuard = AuthGuard();
      final String? authRedirect = authGuard.redirect(context, state, ref);

      // PROTECCIÓN CONTRA BUCLES: 
      if (authRedirect == state.matchedLocation) return null;

      return authRedirect;
    },

    // ── Definición de Rutas Modulares ───────────────────────────
    routes: [
      // Splash inicial
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),

      // Rutas de Autenticación
      ...AuthRoutes.routes,

      // Rutas de la aplicación principal (con BottomNav)
      MainShell.route,

      // ── Rutas Globales (Modales / Fullscreen) ─────────────────
      GoRoute(
        path: RoutePaths.paywall,
        name: RouteNames.paywall,
        pageBuilder: (context, state) => PageTransitions.modalUp(
          context: context,
          state: state,
          child: Scaffold(
            appBar: AppBar(title: const Text('Upgrade a VIP')),
            body: const Center(child: Text('Paywall Content')),
          ),
        ),
      ),

      GoRoute(
        path: RoutePaths.calendar,
        name: RouteNames.calendar,
        pageBuilder: (context, state) => PageTransitions.slideRight(
          context: context,
          state: state,
          child: const EconomicCalendarPage(),
        ),
      ),
    ],
  );
});

/// Helper para notificar cambios al Router
class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Helper para convertir un Stream a un Listenable para GoRouter
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  
  late final StreamSubscription<dynamic> _subscription;
  
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
