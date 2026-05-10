// lib/features/news/data/repositories/market_repository.dart
//
// Implementación del repositorio de mercado.
// Sigue el patrón de la aplicación: consume el datasource y expone
// los datos a los providers.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../datasources/market_remote_datasource.dart';
import '../../domain/entities/economic_event_entity.dart';
import '../../domain/entities/contextual_alert_entity.dart';

part 'market_repository.g.dart';

@riverpod
MarketRepository marketRepository(Ref ref) {
  return MarketRepository(ref.watch(marketRemoteDatasourceProvider));
}

class MarketRepository {
  final MarketRemoteDatasource _datasource;

  MarketRepository(this._datasource);

  Future<List<EconomicEventEntity>> getTodayEvents() => _datasource.getTodayEvents();

  Future<List<EconomicEventEntity>> getWeekEvents() => _datasource.getWeekEvents();

  Future<List<EconomicEventEntity>> getHighImpactEvents({int days = 7}) =>
      _datasource.getHighImpactEvents(days: days);

  Future<List<ContextualAlertEntity>> getContextAlerts({int minutes = 60}) =>
      _datasource.getContextAlerts(minutes: minutes);

  Future<List<EconomicEventEntity>> getEventsForCurrency(String currency, {int days = 3}) =>
      _datasource.getEventsForCurrency(currency, days: days);
}
