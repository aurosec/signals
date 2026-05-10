import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/network_exception.dart';
import '../../../../core/domain/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/signal_admin_repository.dart';

class SignalAdminRepositoryImpl implements SignalAdminRepository {
  final ApiClient _api;

  SignalAdminRepositoryImpl(this._api);

  @override
  Future<Either<Failure, Map<String, dynamic>>> getDashboardStats() async {
    try {
      final response = await _api.get('/admin/signals/stats');
      return right(response.data as Map<String, dynamic>);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createSignal(AdminSignalForm form) async {
    try {
      final response = await _api.post('/admin/signals', body: form.toJson());
      return right(response.data['signalId'] as String);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> moveSLToBreakEven({
    required String signalId,
    required int expectedVersion,
    bool sendNotification = true,
  }) async {
    try {
      await _api.post('/admin/signals/$signalId/sl/move-to-be', body: {
        'expectedVersion': expectedVersion,
        'sendNotification': sendNotification,
        'confirm': true,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateStopLoss({
    required String signalId,
    required int expectedVersion,
    required double newSl,
    String? reason,
    bool sendNotification = true,
  }) async {
    try {
      await _api.patch('/admin/signals/$signalId/sl', body: {
        'expectedVersion': expectedVersion,
        'newSl': newSl,
        'reason': reason ?? 'manual',
        'sendNotification': sendNotification,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateTakeProfitPrice({
    required String signalId,
    required int expectedVersion,
    required int tpIndex,
    required double newPrice,
    required double newPercentage,
    bool sendNotification = true,
  }) async {
    try {
      await _api.patch('/admin/signals/$signalId/tp/$tpIndex', body: {
        'expectedVersion': expectedVersion,
        'newPrice': newPrice,
        'newPercentage': newPercentage,
        'sendNotification': sendNotification,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> closeSignal({
    required String signalId,
    required int expectedVersion,
    required String reason,
    required double closedAtPrice,
    double? result,
  }) async {
    try {
      await _api.post('/admin/signals/$signalId/close', body: {
        'expectedVersion': expectedVersion,
        'reason': reason,
        'closedAtPrice': closedAtPrice,
        'result': result,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, dynamic>> listSignals({
    String? status,
    String? market,
    int limit = 30,
    int page = 1,
  }) async {
    try {
      final response = await _api.get('/admin/signals', queryParameters: {
        if (status != null) 'status': status,
        if (market != null) 'market': market,
        'limit': limit,
        'page': page,
      });
      return right(response.data);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<dynamic>>> getSignalEventHistory(String signalId) async {
    try {
      final response = await _api.get('/admin/signals/$signalId/events');
      return right(response.data as List<dynamic>);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addTakeProfit({
    required String signalId,
    required int expectedVersion,
    required double price,
    required double percentage,
    required bool sendNotification,
  }) async {
    try {
      await _api.post('/admin/signals/$signalId/tp', body: {
        'expectedVersion': expectedVersion,
        'price': price,
        'percentage': percentage,
        'sendNotification': sendNotification,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> partialClose({
    required String signalId,
    required int expectedVersion,
    required double percentage,
    required double closePrice,
    required double profitPercent,
    required bool sendNotification,
  }) async {
    try {
      await _api.post('/admin/signals/$signalId/partial-close', body: {
        'expectedVersion': expectedVersion,
        'percentage': percentage,
        'closePrice': closePrice,
        'profitPercent': profitPercent,
        'sendNotification': sendNotification,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateSignal({
    required String signalId,
    required int expectedVersion,
    String? analysis,
    String? imageUrl,
    bool? isVip,
  }) async {
    try {
      await _api.patch('/admin/signals/$signalId/meta', body: {
        'expectedVersion': expectedVersion,
        if (analysis != null) 'analysis': analysis,
        if (imageUrl != null) 'imageUrl': imageUrl,
        if (isVip != null) 'isVip': isVip,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> activateSignal({
    required String signalId,
    required int expectedVersion,
  }) async {
    try {
      await _api.post('/admin/signals/$signalId/activate', body: {
        'expectedVersion': expectedVersion,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markTpHit({
    required String signalId,
    required int expectedVersion,
    required int tpIndex,
    required double hitPrice,
    required double profitPercent,
  }) async {
    try {
      await _api.post('/admin/signals/$signalId/tp-hit', body: {
        'expectedVersion': expectedVersion,
        'tpIndex': tpIndex,
        'hitPrice': hitPrice,
        'profitPercent': profitPercent,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> cancelSignal({
    required String signalId,
    required int expectedVersion,
  }) async {
    try {
      await _api.delete('/admin/signals/$signalId', body: {
        'expectedVersion': expectedVersion,
      });
      return right(unit);
    } on NetworkException catch (e) {
      return left(_handleFailure(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  /// Extrae el mensaje de error real del backend
  Failure _handleFailure(NetworkException e) {
    if (e.statusCode == 409) {
      return ConflictFailure(e.message);
    }
    return ServerFailure(e.message);
  }
}
