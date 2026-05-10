// ═══════════════════════════════════════════════════════════════
// lib/router/names.dart
// 
// Nombres de rutas fuertemente tipados.
// Evitamos hardcodear strings en la UI.
// ═══════════════════════════════════════════════════════════════

class RouteNames {
  const RouteNames._();

  // Root
  static const splash = 'splash';
  static const forceUpdate = 'force_update';

  // Auth
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgot_password';

  // Main Shell (Bottom Navigation)
  static const signals = 'signals';
  static const academy = 'academy';
  static const results = 'results';
  static const profile = 'profile';
  static const calendar = 'calendar';

  // Sub-routes
  static const signalDetail = 'signal_detail';
  static const paywall = 'paywall';
  static const settings = 'settings';
  
  // Admin
  static const admin             = 'admin';
  static const adminSignals      = 'admin_signals';
  static const adminSignalCreate = 'admin_signal_create';
  static const adminSignalEdit   = 'admin_signal_edit';
  static const adminUsers        = 'admin_users';
}

class RoutePaths {
  const RoutePaths._();

  // Root
  static const splash = '/';
  static const forceUpdate = '/force-update';

  // Auth
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  // Main Shell
  static const signals = '/signals';
  static const academy = '/academy';
  static const results = '/results';
  static const profile = '/profile';
  static const calendar = '/calendar';

  // Sub-routes (relativas al padre en GoRouter)
  static const signalDetail = ':id'; // p.ej: /signals/123
  static const paywall = '/paywall'; // p.ej: /paywall (ruta modal global)
  static const settings = 'settings'; // p.ej: /profile/settings

  // Admin
  static const admin             = '/admin';
  static const adminSignals      = 'signals';          // → /admin/signals
  static const adminSignalCreate = 'create';           // → /admin/signals/create
  static const adminSignalEdit   = ':id/edit';         // → /admin/signals/:id/edit
  static const adminUsers        = 'users';            // → /admin/users
}
