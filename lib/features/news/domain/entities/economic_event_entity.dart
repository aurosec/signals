// lib/features/news/domain/entities/economic_event_entity.dart
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'economic_event_entity.freezed.dart';
part 'economic_event_entity.g.dart';

/// Nivel de impacto del evento económico
enum ImpactLevel { low, medium, high }

/// Categoría del evento
enum EventCategory {
  interestRate,
  inflation,
  employment,
  growth,
  manufacturing,
  housing,
  trade,
  consumer,
  speech,
  other,
}

/// Entidad central del calendario económico.
/// Mapea 1:1 con EconomicEvent del backend.
@freezed
abstract class EconomicEventEntity with _$EconomicEventEntity {
  const EconomicEventEntity._();

  const factory EconomicEventEntity({
    required String id,
    required String title,
    required String country,
    required String currency,
    required ImpactLevel impact,
    required EventCategory category,
    required DateTime scheduledAt,
    required String source,
    required bool isReleased,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? forecast,
    String? previous,
    String? actual,
    String? unit,
    String? description,
  }) = _EconomicEventEntity;

  factory EconomicEventEntity.fromJson(Map<String, dynamic> json) =>
      _$EconomicEventEntityFromJson(json);

  /// ¿El evento ya ocurrió?
  bool get isPast => scheduledAt.isBefore(DateTime.now());

  /// ¿El evento es hoy?
  bool get isToday {
    final now = DateTime.now();
    return scheduledAt.year == now.year &&
        scheduledAt.month == now.month &&
        scheduledAt.day == now.day;
  }

  /// Minutos restantes hasta el evento
  int get minutesUntil =>
      scheduledAt.difference(DateTime.now()).inMinutes.clamp(0, 999999);

  /// Emoji de impacto para la UI
  String get impactEmoji => switch (impact) {
        ImpactLevel.high => '🔴',
        ImpactLevel.medium => '🟡',
        ImpactLevel.low => '🟢',
      };

  /// Bandera emoji por país
  String get countryFlag => switch (country.toUpperCase()) {
        'US' || 'UNITED STATES' => '🇺🇸',
        'EU' || 'EURO AREA' => '🇪🇺',
        'UK' || 'UNITED KINGDOM' || 'GB' => '🇬🇧',
        'JP' || 'JAPAN' => '🇯🇵',
        'CH' || 'SWITZERLAND' => '🇨🇭',
        'CA' || 'CANADA' => '🇨🇦',
        'AU' || 'AUSTRALIA' => '🇦🇺',
        'NZ' || 'NEW ZEALAND' => '🇳🇿',
        'CN' || 'CHINA' => '🇨🇳',
        _ => '🌍',
      };
}
