// lib/features/signals/data/repositories/signal_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/signal_entity.dart';
import '../../domain/repositories/signals_repository.dart';
import '../datasources/signals_remote_datasource.dart';

part 'signal_repository_impl.g.dart';

@riverpod
SignalsRepository signalsRepository(Ref ref) {
  return SignalsRepositoryImpl(
    dataSource: ref.watch(signalsRemoteDataSourceProvider),
  );
}

class SignalsRepositoryImpl implements SignalsRepository {
  final SignalsRemoteDataSource _dataSource;

  SignalsRepositoryImpl({required SignalsRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Stream<Either<SignalsFailure, List<SignalEntity>>> watchSignals({
    SignalMarket? market,
    SignalStatus? status,
    int limit = 30,
  }) {
    return _dataSource
        .watchSignals(market: market, status: status, limit: limit)
        .map<Either<SignalsFailure, List<SignalEntity>>>(
          (models) => right(models.map((m) => m.toEntity()).toList()),
        )
        .handleError(
          (error) => left(_mapError(error)),
        );
  }

  @override
  Stream<Either<SignalsFailure, SignalEntity>> watchSignalById(String id) {
    return _dataSource
        .watchSignalById(id)
        .map<Either<SignalsFailure, SignalEntity>>(
          (model) => right(model.toEntity()),
        )
        .handleError(
          (error) => left(_mapError(error)),
        );
  }

  @override
  Future<Either<SignalsFailure, List<SignalEntity>>> getSignalsHistory({
    required int page,
    int pageSize = 20,
  }) async {
    try {
      final models = await _dataSource.getSignalsHistory(
        page: page,
        pageSize: pageSize,
      );
      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(_mapError(e));
    }
  }

  @override
  Future<Either<SignalsFailure, Unit>> toggleFollowSignal(
      String signalId) async {
    // TODO: implementar con Firestore transactions
    return right(unit);
  }

  SignalsFailure _mapError(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return const SignalsPermissionFailure();
      }
      return SignalsNetworkFailure(error.message ?? 'Firebase error');
    }
    return SignalsUnknownFailure(error);
  }
}
