// lib/features/signals/domain/usecases/watch_signal_detail_usecase.dart

import 'package:fpdart/fpdart.dart';
import '../entities/signal_entity.dart';
import '../repositories/signals_repository.dart';

class WatchSignalDetailUseCase {
  final SignalsRepository _repository;

  const WatchSignalDetailUseCase(this._repository);

  Stream<Either<SignalsFailure, SignalEntity>> call(String signalId) {
    return _repository.watchSignalById(signalId);
  }
}
