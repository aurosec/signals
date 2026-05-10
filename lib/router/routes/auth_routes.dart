// ═══════════════════════════════════════════════════════════════
// lib/router/routes/auth_routes.dart
// 
// Definición modular de rutas de autenticación.
// ═══════════════════════════════════════════════════════════════

import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
// import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../names.dart';
import '../../core/ui/transitions/page_transitions.dart';

class AuthRoutes {
  static List<GoRoute> get routes => [
    GoRoute(
      path: RoutePaths.login,
      name: RouteNames.login,
      pageBuilder: (context, state) => PageTransitions.fadeScale(
        context: context,
        state: state,
        child: const LoginPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.register,
      name: RouteNames.register,
      pageBuilder: (context, state) => PageTransitions.slideRight(
        context: context,
        state: state,
        child: const RegisterPage(),
      ),
    ),
    // Placeholder para Forgot Password
    /*
    GoRoute(
      path: RoutePaths.forgotPassword,
      name: RouteNames.forgotPassword,
      pageBuilder: (context, state) => PageTransitions.slideRight(
        context: context,
        state: state,
        child: const ForgotPasswordPage(),
      ),
    ),
    */
  ];
}
