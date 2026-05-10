// Excepciones de runtime — lo que LANZA el datasource.
// Son la capa más baja. El repository las captura y convierte a Failures.

class AppException implements Exception {
  final String message;
  final String? code;
  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message${code != null ? ' ($code)' : ''}';
}

/// Errores que vienen de Firebase Auth
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

/// Operación cancelada por el usuario (ej: cerró el diálogo de Google)
class CancelledException extends AppException {
  const CancelledException([super.message = 'Operación cancelada']);
}

/// El servidor no respondió como esperábamos
class ServerException extends AppException {
  const ServerException([super.message = 'Error del servidor']);
}

/// Sin conexión a internet
class NetworkException extends AppException {
  const NetworkException([super.message = 'Sin conexión a internet']);
}
