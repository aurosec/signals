import '../entities/user_entity.dart';

/// Contrato para la autenticación pura (sesiones).
abstract interface class AuthRepository {
  /// Stream reactivo de cambios en la autenticación.
  Stream<UserEntity?> get authStateChanges;

  /// Usuario actual síncrono (solo datos básicos).
  UserEntity? get currentUser;

  Future<UserEntity> loginWithEmail({
    required String email,
    required String password,
  });

  Future<UserEntity> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  Future<UserEntity> signInWithGoogle();

  Future<UserEntity> signInWithApple();

  Future<void> logout();

  Future<void> sendPasswordResetEmail(String email);
}
