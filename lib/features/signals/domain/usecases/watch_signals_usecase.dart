// lib/features/signals/domain/usecases/watch_signals_usecase.dart

import 'package:fpdart/fpdart.dart';
import '../entities/signal_entity.dart';
import '../repositories/signals_repository.dart';

/// Params para filtrar señales
class WatchSignalsParams {
  final SignalMarket? market;
  final SignalStatus? status;
  final int limit;

  const WatchSignalsParams({
    this.market,
    this.status,
    this.limit = 30,
  });

  @override
  bool operator ==(Object other) =>
      other is WatchSignalsParams &&
      other.market == market &&
      other.status == status &&
      other.limit == limit;

  @override
  int get hashCode => Object.hash(market, status, limit);
}

/// Caso de uso: observar señales activas en tiempo real.
/// Contiene la lógica de negocio: ordenamiento, separación VIP/free.
class WatchSignalsUseCase {
  final SignalsRepository _repository;

  const WatchSignalsUseCase(this._repository);

  Stream<Either<SignalsFailure, List<SignalEntity>>> call(
    WatchSignalsParams params,
  ) {
    return _repository
        .watchSignals(
          market: params.market,
          status: params.status,
          limit: params.limit,
        )
        .map(
          (result) => result.map(
            (signals) => _sortAndFilter(signals),
          ),
        );
  }

  List<SignalEntity> _sortAndFilter(List<SignalEntity> signals) {
    // Orden: activas primero, luego pending, luego cerradas
    // Dentro de activas: VIP primero para generar aspiración
    return signals
      ..sort((a, b) {
        final statusOrder = _statusPriority(a.status) -
            _statusPriority(b.status);
        if (statusOrder != 0) return statusOrder;
        // Más recientes primero dentro del mismo estado
        return b.createdAt.compareTo(a.createdAt);
      });
  }

  int _statusPriority(SignalStatus status) => switch (status) {
        SignalStatus.active => 0,
        SignalStatus.tp1Hit => 1,
        SignalStatus.tp2Hit => 1,
        SignalStatus.tp3Hit => 1,
        SignalStatus.pending => 2,
        SignalStatus.fullTarget => 3,
        SignalStatus.closedProfit => 3,
        SignalStatus.stopLoss => 4,
        SignalStatus.closedLoss => 4,
        SignalStatus.cancelled => 5,
        SignalStatus.expired => 5,
      };
}
