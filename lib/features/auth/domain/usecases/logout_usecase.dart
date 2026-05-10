import 'package:fpdart/fpdart.dart';

import '../../../../core/domain/failures.dart';
import '../repositories/auth_repository.dart';

class Logout {
  final AuthRepository _repository;

  const Logout(this._repository);

  Future<Either<Failure, void>> call() async {
    try {
      await _repository.logout();
      return right(null);
    } catch (e) {
      return left(AuthFailure.fromException(e));
    }
  }
}
