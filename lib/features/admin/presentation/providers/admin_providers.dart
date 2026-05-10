// lib/features/admin/presentation/providers/admin_providers.dart
//
// Providers del admin panel.
// Sigue el patrón @riverpod + AsyncValue + Either<AppFailure, T>
// idéntico al resto del proyecto.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/domain/failures.dart';
import '../../../signals/domain/entities/signal_entity.dart';
import '../../di/admin_providers.dart';
import '../../domain/entities/admin_entities.dart';

part 'admin_providers.g.dart';

// ══════════════════════════════════════════════════════════════
// DASHBOARD
// ══════════════════════════════════════════════════════════════

@riverpod
Future<DashboardStats> dashboardStats(Ref ref) async {
  final repo = ref.watch(signalAdminRepositoryProvider);
  final result = await repo.getDashboardStats();
  return result.fold(
    (f) => throw Exception(f.message),
    (data) => DashboardStats.fromJson(data),
  );
}

// ══════════════════════════════════════════════════════════════
// LISTA DE SEÑALES (con filtros)
// ══════════════════════════════════════════════════════════════

class AdminSignalsFilter {
  final String? status;
  final String? market;
  final int limit;
  final int page;

  const AdminSignalsFilter({
    this.status,
    this.market,
    this.limit = 30,
    this.page = 1,
  });
}

@riverpod
class AdminSignalsFilterNotifier extends _$AdminSignalsFilterNotifier {
  @override
  AdminSignalsFilter build() => const AdminSignalsFilter();

  void setStatus(String? status) =>
      state = AdminSignalsFilter(status: status, market: state.market);

  void setMarket(String? market) =>
      state = AdminSignalsFilter(status: state.status, market: market);

  void nextPage() =>
      state = AdminSignalsFilter(
        status: state.status,
        market: state.market,
        page: state.page + 1,
      );

  void reset() => state = const AdminSignalsFilter();
}

@riverpod
Future<AdminSignalsList> adminSignalsList(Ref ref) async {
  final filter = ref.watch(adminSignalsFilterProvider);
  final repo = ref.watch(signalAdminRepositoryProvider);
  final result = await repo.listSignals(
    status: filter.status,
    market: filter.market,
    limit: filter.limit,
    page: filter.page,
  );
  return result.fold(
    (f) => throw Exception(f.message),
    (data) => AdminSignalsList.fromJson(data as Map<String, dynamic>),
  );
}

// ══════════════════════════════════════════════════════════════
// HISTORIAL DE EVENTOS DE UNA SEÑAL (para detail/edit page)
// ══════════════════════════════════════════════════════════════

@riverpod
Future<List<AdminSignalEvent>> signalEventHistory(
  Ref ref,
  String signalId,
) async {
  final repo = ref.watch(signalAdminRepositoryProvider);
  final result = await repo.getSignalEventHistory(signalId);
  return result.fold(
    (f) => throw Exception(f.message),
    (events) => events
        .map((e) => AdminSignalEvent.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

// ══════════════════════════════════════════════════════════════
// FORMULARIO — CREAR SEÑAL
// ══════════════════════════════════════════════════════════════

@riverpod
class AdminSignalFormNotifier extends _$AdminSignalFormNotifier {
  @override
  AdminSignalForm build() => AdminSignalForm.empty();

  void updatePair(String v) => state = state.copyWith(pair: v.toUpperCase());
  void updateDirection(SignalDirection v) => state = state.copyWith(direction: v);
  void updateMarket(SignalMarket v) => state = state.copyWith(market: v);
  void updateTimeframe(String v) => state = state.copyWith(timeframe: v);
  void updateEntryPrice(double v) => state = state.copyWith(entryPrice: v);
  void updateStopLoss(double v) => state = state.copyWith(stopLoss: v);
  void updateIsVip(bool v) => state = state.copyWith(isVip: v);
  void updateAnalysis(String v) => state = state.copyWith(analysis: v);

  void updateTp(int index, {double? price, double? percentage}) {
    final tps = state.takeProfits.map((tp) {
      if (tp.index != index) return tp;
      return tp.copyWith(
        price: price ?? tp.price,
        percentage: percentage ?? tp.percentage,
      );
    }).toList();
    state = state.copyWith(takeProfits: tps);
  }

  void reset() => state = AdminSignalForm.empty();
}

@riverpod
class AdminCreateSignalNotifier extends _$AdminCreateSignalNotifier {
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> submit(AdminSignalForm form) async {
    if (!form.isValid) return;
    state = const AsyncLoading();

    final result = await ref.read(signalAdminRepositoryProvider).createSignal(form);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (id) {
        ref.read(adminSignalFormProvider.notifier).reset();
        return AsyncData(id);
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// OPERACIONES DE EDICIÓN TOTAL — estado de cada acción
// ══════════════════════════════════════════════════════════════

/// Estado compartido para todas las operaciones de edición.
/// Se resetea automáticamente después de cada operación.
@riverpod
class AdminSignalOperationNotifier extends _$AdminSignalOperationNotifier {
  @override
  AsyncValue<Unit?> build() => const AsyncData(null);

  // ── SL a Break Even ────────────────────────────────────────

  Future<void> moveSLToBreakEven(
    String signalId, {
    required int expectedVersion,
    required bool sendNotification,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).moveSLToBreakEven(
            signalId: signalId,
            expectedVersion: expectedVersion,
            sendNotification: sendNotification,
          ),
    );
  }

  // ── Actualizar SL ──────────────────────────────────────────

  Future<void> updateStopLoss(
    String signalId, {
    required int expectedVersion,
    required double newSl,
    required bool sendNotification,
    String? reason,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).updateStopLoss(
            signalId: signalId,
            expectedVersion: expectedVersion,
            newSl: newSl,
            sendNotification: sendNotification,
            reason: reason,
          ),
    );
  }

  // ── Actualizar precio de TP ────────────────────────────────

  Future<void> updateTpPrice(
    String signalId, {
    required int expectedVersion,
    required int tpIndex,
    required double newPrice,
    required double newPercentage,
    required bool sendNotification,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).updateTakeProfitPrice(
            signalId: signalId,
            expectedVersion: expectedVersion,
            tpIndex: tpIndex,
            newPrice: newPrice,
            newPercentage: newPercentage,
            sendNotification: sendNotification,
          ),
    );
  }

  // ── Agregar TP ─────────────────────────────────────────────

  Future<void> addTakeProfit(
    String signalId, {
    required int expectedVersion,
    required double price,
    required double percentage,
    required bool sendNotification,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).addTakeProfit(
            signalId: signalId,
            expectedVersion: expectedVersion,
            price: price,
            percentage: percentage,
            sendNotification: sendNotification,
          ),
    );
  }

  // ── Cierre parcial ─────────────────────────────────────────

  Future<void> partialClose(
    String signalId, {
    required int expectedVersion,
    required double percentage,
    required double closePrice,
    required double profitPercent,
    required bool sendNotification,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).partialClose(
            signalId: signalId,
            expectedVersion: expectedVersion,
            percentage: percentage,
            closePrice: closePrice,
            profitPercent: profitPercent,
            sendNotification: sendNotification,
          ),
    );
  }

  // ── Marcar TP hit ──────────────────────────────────────────

  Future<void> markTpHit(
    String signalId, {
    required int expectedVersion,
    required int tpIndex,
    required double hitPrice,
    required double profitPercent,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).markTpHit(
            signalId: signalId,
            expectedVersion: expectedVersion,
            tpIndex: tpIndex,
            hitPrice: hitPrice,
            profitPercent: profitPercent,
          ),
    );
  }

  // ── Activar señal ──────────────────────────────────────────

  Future<void> activateSignal(String signalId, {required int expectedVersion}) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).activateSignal(
            signalId: signalId,
            expectedVersion: expectedVersion,
          ),
    );
  }

  // ── Cerrar señal ───────────────────────────────────────────

  Future<void> closeSignal(
    String signalId, {
    required int expectedVersion,
    required String reason,
    required double closedAtPrice,
    double? result,
  }) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).closeSignal(
            signalId: signalId,
            expectedVersion: expectedVersion,
            reason: reason,
            closedAtPrice: closedAtPrice,
            result: result,
          ),
    );
  }

  // ── Cancelar señal ─────────────────────────────────────────

  Future<void> cancelSignal(String signalId, {required int expectedVersion}) async {
    await _execute(
      () => ref.read(signalAdminRepositoryProvider).cancelSignal(
            signalId: signalId,
            expectedVersion: expectedVersion,
          ),
    );
  }

  // ── Helper interno ─────────────────────────────────────────

  Future<void> _execute(
    Future<Either<Failure, Unit>> Function() action,
  ) async {
    state = const AsyncLoading();
    final result = await action();
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) => const AsyncData(unit),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// USUARIOS
// ══════════════════════════════════════════════════════════════

@riverpod
Future<List<AdminUserSummary>> adminUsers(
  Ref ref, {
  String? tier,
  String? search,
  int limit = 50,
}) async {
  final repo = ref.watch(userAdminRepositoryProvider);
  final result = await repo.listUsers(tier: tier, search: search, limit: limit);
  return result.fold(
    (f) => throw Exception(f.message),
    (users) => users,
  );
}

@riverpod
class AdminUpdateUserTierNotifier extends _$AdminUpdateUserTierNotifier {
  @override
  AsyncValue<Unit?> build() => const AsyncData(null);

  Future<void> updateTier(
    String uid,
    String tier, {
    DateTime? expiresAt,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(userAdminRepositoryProvider)
        .updateUserTier(uid, tier, expiresAt: expiresAt);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) {
        // Invalidar la lista de usuarios para que se recargue
        ref.invalidate(adminUsersProvider);
        return const AsyncData(unit);
      },
    );
  }
}