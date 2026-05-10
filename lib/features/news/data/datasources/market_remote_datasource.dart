// lib/features/news/data/datasources/market_remote_datasource.dart
//
// Datasource remoto para el módulo de mercado.
// Consume los endpoints de MarketController del backend.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/economic_event_entity.dart';
import '../../domain/entities/contextual_alert_entity.dart';

part 'market_remote_datasource.g.dart';

@riverpod
MarketRemoteDatasource marketRemoteDatasource(Ref ref) {
  return MarketRemoteDatasource(ref.watch(apiClientProvider));
}

class MarketRemoteDatasource {
  final ApiClient _api;

  MarketRemoteDatasource(this._api);

  /// Eventos de hoy
  Future<List<EconomicEventEntity>> getTodayEvents() async {
    final response = await _api.get('/market/events/today');
    return _parseEvents(response.data);
  }

  /// Eventos de la semana
  Future<List<EconomicEventEntity>> getWeekEvents() async {
    final response = await _api.get('/market/events/week');
    return _parseEvents(response.data);
  }

  /// Solo eventos de alto impacto
  Future<List<EconomicEventEntity>> getHighImpactEvents({int days = 7}) async {
    final response = await _api.get(
      '/market/events/high-impact',
      queryParameters: {'days': days.toString()},
    );
    return _parseEvents(response.data);
  }

  /// Eventos por moneda
  Future<List<EconomicEventEntity>> getEventsForCurrency(
    String currency, {
    int days = 3,
  }) async {
    final response = await _api.get(
      '/market/events/currency/$currency',
      queryParameters: {'days': days.toString()},
    );
    return _parseEvents(response.data);
  }

  /// Rango de fechas custom
  Future<List<EconomicEventEntity>> getEvents({
    required DateTime from,
    required DateTime to,
  }) async {
    final response = await _api.get(
      '/market/events',
      queryParameters: {
        'from': from.toIso8601String().split('T')[0],
        'to': to.toIso8601String().split('T')[0],
      },
    );
    return _parseEvents(response.data);
  }

  /// Alertas contextuales para señales activas
  Future<List<ContextualAlertEntity>> getContextAlerts({
    int minutes = 60,
  }) async {
    final response = await _api.get(
      '/market/context/alerts',
      queryParameters: {'minutes': minutes.toString()},
    );
    return _parseAlerts(response.data);
  }

  // ── Parsers ───────────────────────────────────────────────────

  List<EconomicEventEntity> _parseEvents(dynamic data) {
    final list = (data['data'] as List?) ?? [];
    return list
        .map((e) => EconomicEventEntity.fromJson(
              Map<String, dynamic>.from(e as Map),
            ))
        .toList();
  }

  List<ContextualAlertEntity> _parseAlerts(dynamic data) {
    final list = (data['data'] as List?) ?? [];
    return list.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      // Flatten signal context into the alert for convenience
      final signal = map['signal'] as Map?;
      return ContextualAlertEntity.fromJson({
        'eventId': map['eventId'],
        'signalId': signal?['signalId'] ?? '',
        'pair': signal?['pair'] ?? '',
        'direction': signal?['direction'] ?? '',
        'riskLevel': map['riskLevel'],
        'headline': map['headline'],
        'detail': map['detail'],
        'recommendation': map['recommendation'],
        'generatedAt': map['generatedAt'],
      });
    }).toList();
  }
}
