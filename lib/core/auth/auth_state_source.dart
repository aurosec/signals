import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/di/auth_providers.dart';
import '../../features/auth/presentation/states/auth_state.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';

/// Abstracción de la fuente de estado de autenticación.
/// Permite que los guards no dependan de una implementación concreta,
/// facilitando el testing y la modularidad.
abstract interface class AuthStateSource {
  /// Estado actual síncrono.
  AuthState get currentState;
  
  /// Stream de cambios de estado.
  Stream<AuthState> get stateStream;
}

/// Implementación de [AuthStateSource] basada en el controlador de Riverpod.
class ControllerAuthStateSource implements AuthStateSource {
  ControllerAuthStateSource(this._ref);
  final Ref _ref;

  @override
  AuthState get currentState => _ref.read(authControllerProvider);

  @override
  Stream<AuthState> get stateStream => _ref.read(authRepositoryProvider).authStateChanges.map((user) {
    return user != null 
        ? AuthState.authenticated(user) 
        : const AuthState.unauthenticated();
  });
}

/// Implementación de [AuthStateSource] basada directamente en los cambios de Firebase.
class FirebaseAuthStateSource implements AuthStateSource {
  FirebaseAuthStateSource(this._ref);
  final Ref _ref;

  @override
  AuthState get currentState {
    final asyncValue = _ref.read(authStateChangesProvider);
    return asyncValue.when(
      data: (user) => user != null 
          ? AuthState.authenticated(user) 
          : const AuthState.unauthenticated(),
      loading: () => const AuthState.loading(),
      error: (e, _) => AuthState.error(e.toString()),
    );
  }

  @override
  Stream<AuthState> get stateStream => 
    _ref.read(authRepositoryProvider).authStateChanges.map((user) {
      return user != null 
          ? AuthState.authenticated(user) 
          : const AuthState.unauthenticated();
    });
}
