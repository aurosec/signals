import 'package:equatable/equatable.dart';
import 'exceptions.dart';

/// Failures del dominio — lo que RETORNA el usecase via Either.
/// Son inmutables, comparables, y no dependen de Firebase ni de nada externo.
/// La UI solo conoce Failures, nunca Exceptions.
abstract class Failure extends Equatable {
  final String message;
  final String? code;
  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => message;
}

// ─── Auth ───────────────────────────────────────────────

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});

  /// Convierte códigos de error de Firebase a mensajes en español.
  factory AuthFailure.fromCode(String code) {
    return switch (code) {
      'user-not-found'       => const AuthFailure('Usuario no encontrado', code: 'user-not-found'),
      'wrong-password'       => const AuthFailure('Contraseña incorrecta', code: 'wrong-password'),
      'invalid-credential'   => const AuthFailure('Credenciales inválidas'),
      'email-already-in-use' => const AuthFailure('Este email ya está registrado'),
      'weak-password'        => const AuthFailure('Contraseña muy débil (mínimo 6 caracteres)'),
      'invalid-email'        => const AuthFailure('El formato del email no es válido'),
      'user-disabled'        => const AuthFailure('Esta cuenta ha sido deshabilitada'),
      'too-many-requests'    => const AuthFailure('Demasiados intentos. Espera unos minutos'),
      'network-request-failed' => const AuthFailure('Sin conexión. Verifica tu internet'),
      'operation-not-allowed'  => const AuthFailure('Método de login no habilitado'),
      _                      => AuthFailure('Error de autenticación ($code)', code: code),
    };
  }

  /// Convierte cualquier excepción en un Failure con mensaje legible.
  factory AuthFailure.fromException(Object e) {
    if (e is AuthException) {
      return e.code != null
          ? AuthFailure.fromCode(e.code!)
          : AuthFailure(e.message);
    }
    if (e is CancelledException) return AuthFailure(e.message);
    if (e is NetworkException)   return AuthFailure(e.message);
    return AuthFailure('Error inesperado: ${e.toString()}');
  }
}

// ─── Otros failures del sistema ──────────────────────────

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión a internet']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error del servidor']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'No tienes permiso para esto']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recurso no encontrado']);
}

class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// Alias de compatibilidad — el nombre canónico es [Failure].
/// Usado por la capa de presentación del admin panel.
typedef AppFailure = Failure;