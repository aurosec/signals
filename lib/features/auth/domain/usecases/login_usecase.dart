import 'package:fpdart/fpdart.dart';

import '../../../../core/domain/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Caso de uso: Login con email y password.
class LoginWithEmail {
  final AuthRepository _repository;

  const LoginWithEmail(this._repository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) async {
    final emailTrimmed = email.trim().toLowerCase();

    if (emailTrimmed.isEmpty) {
      return left(const ValidationFailure('El email es requerido'));
    }
    if (!_isValidEmail(emailTrimmed)) {
      return left(const ValidationFailure('Ingresa un email válido'));
    }
    if (password.isEmpty) {
      return left(const ValidationFailure('La contraseña es requerida'));
    }
    if (password.length < 6) {
      return left(const ValidationFailure('La contraseña debe tener al menos 6 caracteres'));
    }

    try {
      final user = await _repository.loginWithEmail(
        email: emailTrimmed,
        password: password,
      );
      return right(user);
    } catch (e) {
      return left(AuthFailure.fromException(e));
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(email);
  }
}
