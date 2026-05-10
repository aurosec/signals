import 'package:fpdart/fpdart.dart';

import '../../../../core/domain/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterWithEmail {
  final AuthRepository _repository;

  const RegisterWithEmail(this._repository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
    required String confirmPassword,
    String? displayName,
  }) async {
    final emailTrimmed = email.trim().toLowerCase();
    final nameTrimmed = displayName?.trim();

    if (emailTrimmed.isEmpty) {
      return left(const ValidationFailure('El email es requerido'));
    }
    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(emailTrimmed)) {
      return left(const ValidationFailure('Ingresa un email válido'));
    }
    if (password.length < 6) {
      return left(const ValidationFailure('La contraseña debe tener al menos 6 caracteres'));
    }
    if (password != confirmPassword) {
      return left(const ValidationFailure('Las contraseñas no coinciden'));
    }
    if (nameTrimmed != null && nameTrimmed.length < 2) {
      return left(const ValidationFailure('El nombre debe tener al menos 2 caracteres'));
    }

    try {
      final user = await _repository.registerWithEmail(
        email: emailTrimmed,
        password: password,
        displayName: nameTrimmed,
      );
      return right(user);
    } catch (e) {
      return left(AuthFailure.fromException(e));
    }
  }
}
