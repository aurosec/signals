// lib/router/routes/admin_routes.dart
//
// Rutas del admin panel, desacopladas y modulares.
// Mismo patrón que auth_routes.dart.
// Se insertan en el ShellRoute del MainShell.

import 'package:go_router/go_router.dart';

import '../names.dart';
import '../../core/ui/transitions/page_transitions.dart';

// Páginas del admin (se importan cuando existan)
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_signals_list_page.dart';
import '../../features/admin/presentation/pages/create_signal_page.dart';
import '../../features/admin/presentation/pages/admin_signal_edit_page.dart';
import '../../features/admin/presentation/pages/admin_users_page.dart';


class AdminRoutes {
  /// GoRoute raíz del admin — se añade al ShellRoute de MainShell
  static GoRoute get route => GoRoute(
        path: RoutePaths.admin,
        name: RouteNames.admin,
        redirect: (context, state) {
          // Componer guards: el AppRouter ya tiene el Ref disponible
          // El redirect del GoRouter llama a los guards en orden.
          // Como el GoRouter en tu proyecto usa Ref via el routerProvider,
          // pasamos context y state — el Ref se obtiene via ProviderScope.
          return null; // El guard real está en el redirect global del GoRouter
        },
        pageBuilder: (context, state) => PageTransitions.fadeScale(
          context: context,
          state: state,
          child: const AdminDashboardPage(),
        ),
        routes: [
          // ── Señales ──────────────────────────────────────────
          GoRoute(
            path: RoutePaths.adminSignals,
            name: RouteNames.adminSignals,
            pageBuilder: (context, state) => PageTransitions.slideRight(
              context: context,
              state: state,
              child: const AdminSignalsListPage(),
            ),
            routes: [
              // Crear señal nueva
              GoRoute(
                path: RoutePaths.adminSignalCreate,
                name: RouteNames.adminSignalCreate,
                pageBuilder: (context, state) => PageTransitions.slideRight(
                  context: context,
                  state: state,
                  child: const CreateSignalPage(),
                ),
              ),
              // Editar señal existente (edición total)
              GoRoute(
                path: RoutePaths.adminSignalEdit,
                name: RouteNames.adminSignalEdit,
                pageBuilder: (context, state) => PageTransitions.slideRight(
                  context: context,
                  state: state,
                  child: AdminSignalEditPage(
                    signalId: state.pathParameters['id']!,
                  ),
                ),
              ),
            ],
          ),
          // ── Usuarios ─────────────────────────────────────────
          GoRoute(
            path: RoutePaths.adminUsers,
            name: RouteNames.adminUsers,
            pageBuilder: (context, state) => PageTransitions.slideRight(
              context: context,
              state: state,
              child: const AdminUsersPage(),
            ),
          ),
        ],
      );
}

// ── Extensión de RoutePaths — agrega estas constantes a tu names.dart ─────────
//
// En lib/router/names.dart, agrega:
//
// class RoutePaths {
//   // ... existentes ...
//   static const admin             = '/admin';
//   static const adminSignals      = 'signals';          // → /admin/signals
//   static const adminSignalCreate = 'create';           // → /admin/signals/create
//   static const adminSignalEdit   = ':id/edit';         // → /admin/signals/:id/edit
//   static const adminUsers        = 'users';            // → /admin/users
// }
//
// class RouteNames {
//   // ... existentes ...
//   static const admin             = 'admin';
//   static const adminSignals      = 'admin_signals';
//   static const adminSignalCreate = 'admin_signal_create';
//   static const adminSignalEdit   = 'admin_signal_edit';
//   static const adminUsers        = 'admin_users';
// }