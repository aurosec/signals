// lib/router/routes/main_shell.dart
//
// PATCH sobre el archivo existente.
// Cambios:
//   1. _MainShellScaffold: StatelessWidget → ConsumerWidget
//   2. NavigationBar: destinations dinámico (5to tab si isAdmin)
//   3. _calculateSelectedIndex: soporta /admin
//   4. AdminRoutes.route añadido al ShellRoute
//
// El resto del archivo es IDÉNTICO al original.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';  // ← NUEVO
import 'package:go_router/go_router.dart';
import '../names.dart';
import '../../core/ui/transitions/page_transitions.dart';
import '../../features/auth/di/auth_providers.dart';       // ← NUEVO

import '../../features/signals/presentation/pages/signals_list_page.dart';
import '../../features/signals/presentation/pages/signal_detail_page.dart';
import 'admin_routes.dart';                                // ← NUEVO

class MainShell {
  static ShellRoute get route => ShellRoute(
    builder: (context, state, child) {
      return _MainShellScaffold(child: child);
    },
    routes: [
      // ── Tab 1: Signals ──
      GoRoute(
        path: RoutePaths.signals,
        name: RouteNames.signals,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: SignalsListPage(),
        ),
        routes: [
          GoRoute(
            path: RoutePaths.signalDetail,
            name: RouteNames.signalDetail,
            pageBuilder: (context, state) => PageTransitions.slideRight(
              context: context,
              state: state,
              child: SignalDetailPage(
                signalId: state.pathParameters['id']!,
              ),
            ),
          ),
        ],
      ),
      // ── Tab 2: Results ──
      GoRoute(
        path: RoutePaths.results,
        name: RouteNames.results,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: Scaffold(body: Center(child: Text('Historial de Resultados'))),
        ),
      ),
      // ── Tab 3: Academy ──
      GoRoute(
        path: RoutePaths.academy,
        name: RouteNames.academy,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: Scaffold(body: Center(child: Text('Academia VIP'))),
        ),
      ),
      // ── Tab 4: Profile ──
      GoRoute(
        path: RoutePaths.profile,
        name: RouteNames.profile,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: Scaffold(body: Center(child: Text('Perfil de Usuario'))),
        ),
        routes: [
          GoRoute(
            path: RoutePaths.settings,
            name: RouteNames.settings,
            pageBuilder: (context, state) => PageTransitions.slideRight(
              context: context,
              state: state,
              child: Scaffold(
                appBar: AppBar(title: const Text('Configuración')),
                body: const Center(child: Text('Settings')),
              ),
            ),
          ),
        ],
      ),

      // ── Tab 5 (dinámico): Admin ──────────────────────────────
      // Solo accesible si isAdmin == true.
      // El AdminRouteGuard en app_router.dart lo protege.
      AdminRoutes.route,                                   // ← NUEVO
    ],
  );
}

// ─── ÚNICO widget modificado ───────────────────────────────────────────────────
// StatelessWidget → ConsumerWidget para leer el rol del usuario.

class _MainShellScaffold extends ConsumerWidget {           // ← CAMBIO
  final Widget child;
  const _MainShellScaffold({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {       // ← CAMBIO
    // Leer si el usuario es admin usando el mismo provider que AuthGuard.
    // .select() evita rebuilds innecesarios — solo reconstruye si isAdmin cambia.
    final isAdmin = ref.watch(                             // ← NUEVO
      authStateChangesProvider.select(
        (async) => async.value?.isAdmin ?? false,
      ),
    );

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context, isAdmin),
        onDestinationSelected: (index) => _onItemTapped(index, context, isAdmin),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Señales',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Resultados',
          ),
          const NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Academia',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
          // Tab de Admin — invisible para usuarios normales
          if (isAdmin)                                     // ← NUEVO
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(Icons.admin_panel_settings),
              label: 'Admin',
            ),
        ],
      ),
    );
  }

  static int _calculateSelectedIndex(BuildContext context, bool isAdmin) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RoutePaths.signals)) return 0;
    if (location.startsWith(RoutePaths.results)) return 1;
    if (location.startsWith(RoutePaths.academy)) return 2;
    if (location.startsWith(RoutePaths.profile)) return 3;
    if (isAdmin && location.startsWith(RoutePaths.admin)) return 4;  // ← NUEVO
    return 0;
  }

  void _onItemTapped(int index, BuildContext context, bool isAdmin) {
    switch (index) {
      case 0: context.goNamed(RouteNames.signals); break;
      case 1: context.goNamed(RouteNames.results); break;
      case 2: context.goNamed(RouteNames.academy); break;
      case 3: context.goNamed(RouteNames.profile); break;
      case 4:
        if (isAdmin) context.goNamed(RouteNames.admin);   // ← NUEVO
        break;
    }
  }
}