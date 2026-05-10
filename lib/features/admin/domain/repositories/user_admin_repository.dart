import 'package:fpdart/fpdart.dart';
import '../../../../core/domain/failures.dart';
import '../../domain/entities/admin_entities.dart';

abstract interface class UserAdminRepository {
  Future<Either<Failure, List<AdminUserSummary>>> listUsers({
    String? tier,
    String? search,
    int limit = 50,
  });

  Future<Either<Failure, Unit>> updateUserTier(
    String uid,
    String tier, {
    DateTime? expiresAt,
  });
}
