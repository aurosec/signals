import 'package:fpdart/fpdart.dart';
import '../../../../core/domain/failures.dart';
import '../../../../core/errors/network_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/user_admin_repository.dart';

class UserAdminRepositoryImpl implements UserAdminRepository {
  final ApiClient _api;

  UserAdminRepositoryImpl(this._api);

  @override
  Future<Either<Failure, List<AdminUserSummary>>> listUsers({
    String? tier,
    String? search,
    int limit = 50,
  }) async {
    try {
      final response = await _api.get(
        '/admin/users',
        queryParameters: {
          if (tier != null) 'tier': tier,
          if (search != null) 'search': search,
          'limit': limit,
        },
      );
      final list = (response.data as List)
          .map((e) => AdminUserSummary.fromJson(e))
          .toList();
      return right(list);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateUserTier(
    String uid,
    String tier, {
    DateTime? expiresAt,
  }) async {
    try {
      await _api.patch(
        '/admin/users/$uid/tier',
        body: {
          'tier': tier,
          if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
        },
      );
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  Failure _handleFailure(NetworkException e) {
    if (e.statusCode == 409) {
      return ConflictFailure(e.message);
    }
    return ServerFailure(e.message);
  }
}
