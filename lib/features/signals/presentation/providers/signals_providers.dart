// lib/features/signals/presentation/providers/signals_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/signal_entity.dart';
import '../../domain/repositories/signals_repository.dart';
import '../../domain/usecases/watch_signals_usecase.dart';
import '../../domain/usecases/watch_signal_detail_usecase.dart';
import '../../data/repositories/signal_repository_impl.dart';
import '../../../auth/di/auth_providers.dart';

part 'signals_providers.g.dart';

// ─── Estado del filtro de la lista ───────────────────────────────────────────

@riverpod
class SignalsFilterNotifier extends _$SignalsFilterNotifier {
  @override
  WatchSignalsParams build() => const WatchSignalsParams();

  void setMarket(SignalMarket? market) {
    state = WatchSignalsParams(
      market: market,
      status: state.status,
      limit: state.limit,
    );
  }

  void setStatus(SignalStatus? status) {
    state = WatchSignalsParams(
      market: state.market,
      status: status,
      limit: state.limit,
    );
  }

  void reset() => state = const WatchSignalsParams();
}

// ─── Stream de señales con filtros aplicados ──────────────────────────────────

@riverpod
Stream<Either<SignalsFailure, List<SignalEntity>>> signalsStream(
  Ref ref,
) {
  final params = ref.watch(signalsFilterProvider);
  final repository = ref.watch(signalsRepositoryProvider);
  final useCase = WatchSignalsUseCase(repository);

  return useCase(params);
}

// ─── Stream de detalle de señal ───────────────────────────────────────────────

@riverpod
Stream<Either<SignalsFailure, SignalEntity>> signalDetailStream(
  Ref ref,
  String signalId,
) {
  final repository = ref.watch(signalsRepositoryProvider);
  final useCase = WatchSignalDetailUseCase(repository);
  return useCase(signalId);
}

// ─── Provider del rol del usuario (conecta con tu auth feature) ───────────────

@riverpod
bool isUserVip(Ref ref) {
  // Conecta con tu UserProfileProvider existente:
  return ref.watch(userProfileProvider).value?.isVip ?? false;
}

// ─── Estado de la tab activa (market filter) ──────────────────────────────────

@riverpod
class ActiveMarketTab extends _$ActiveMarketTab {
  @override
  SignalMarket? build() => null; // null = todos los mercados

  void select(SignalMarket? market) {
    state = market;
    ref.read(signalsFilterProvider.notifier).setMarket(market);
  }
}
