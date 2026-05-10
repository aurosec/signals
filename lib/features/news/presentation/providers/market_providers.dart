// lib/features/news/presentation/providers/market_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/market_repository.dart';
import '../../domain/entities/economic_event_entity.dart';
import '../../domain/entities/contextual_alert_entity.dart';

part 'market_providers.g.dart';

/// Provider para los eventos de hoy
@riverpod
Future<List<EconomicEventEntity>> todayEvents(Ref ref) {
  return ref.watch(marketRepositoryProvider).getTodayEvents();
}

/// Provider para los eventos de la semana
@riverpod
Future<List<EconomicEventEntity>> weekEvents(Ref ref) {
  return ref.watch(marketRepositoryProvider).getWeekEvents();
}

/// Provider para las alertas contextuales (ContextEngine)
@riverpod
Future<List<ContextualAlertEntity>> contextAlerts(Ref ref, {int minutes = 60}) {
  return ref.watch(marketRepositoryProvider).getContextAlerts(minutes: minutes);
}

/// Filtro de impacto para la UI del calendario
@riverpod
class CalendarImpactFilter extends _$CalendarImpactFilter {
  @override
  ImpactLevel? build() => null; // null = Todos

  void setFilter(ImpactLevel? level) => state = level;
}
