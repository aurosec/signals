import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/domain/failures.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../states/auth_state.dart';
import '../../di/auth_providers.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    final authChanges = ref.watch(authStateChangesProvider);

    return authChanges.when(
      data: (user) => user != null
          ? AuthState.authenticated(user)
          : const AuthState.unauthenticated(),
      loading: () => const AuthState.loading(),
      error: (e, stack) {
        if (kDebugMode) {
          debugPrint('❌ [AuthController] Error crítico en el flujo de autenticación:');
          debugPrint('   Mensaje: $e');
          debugPrint('   Stack: $stack');
        }
        return AuthState.error(e.toString());
      },
    );
  }

  // ─── Acciones ────────────────────────────────────────

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    try {
      final usecase = LoginWithEmail(ref.read(authRepositoryProvider));
      final result = await usecase(email: email, password: password);

      state = result.fold(
        (failure) => AuthState.error(failure.message),
        (user)    => AuthState.authenticated(user),
      );
    } catch (e, stack) {
      debugPrint('❌ [AuthController] Error en loginWithEmail: $e');
      debugPrint(stack.toString());
      state = AuthState.error(e.toString());
    }
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String confirmPassword,
    String? displayName,
  }) async {
    state = const AuthState.loading();

    try {
      final usecase = RegisterWithEmail(ref.read(authRepositoryProvider));
      final result = await usecase(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        displayName: displayName,
      );

      state = result.fold(
        (failure) => AuthState.error(failure.message),
        (user)    => AuthState.authenticated(user),
      );
    } catch (e, stack) {
      debugPrint('❌ [AuthController] Error en registerWithEmail: $e');
      debugPrint(stack.toString());
      state = AuthState.error(e.toString());
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();
    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      state = AuthState.authenticated(user);
    } catch (e, stack) {
      debugPrint('❌ [AuthController] Error en signInWithGoogle: $e');
      debugPrint(stack.toString());
      final failure = AuthFailure.fromException(e);
      state = AuthState.error(failure.message);
    }
  }

  Future<void> logout() async {
    state = const AuthState.loading();
    final usecase = Logout(ref.read(authRepositoryProvider));
    final result = await usecase();

    state = result.fold(
      (failure) => AuthState.error(failure.message),
      (_)       => const AuthState.unauthenticated(),
    );
  }

  void clearError() {
    state.whenOrNull(
      error: (_) => state = const AuthState.unauthenticated(),
    );
  }

}
