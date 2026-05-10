// lib/features/news/domain/entities/contextual_alert_entity.dart
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'contextual_alert_entity.freezed.dart';
part 'contextual_alert_entity.g.dart';

/// Nivel de riesgo de la alerta contextual
enum RiskLevel { critical, high, medium, low, neutral }

/// Alerta contextual: un evento económico que afecta una señal activa.
/// Generada por el ContextEngine del backend.
@freezed
abstract class ContextualAlertEntity with _$ContextualAlertEntity {
  const ContextualAlertEntity._();

  const factory ContextualAlertEntity({
    required String eventId,
    required String signalId,
    required String pair,
    required String direction,
    required RiskLevel riskLevel,
    required String headline,
    required String detail,
    required String recommendation,
    required DateTime generatedAt,
  }) = _ContextualAlertEntity;

  factory ContextualAlertEntity.fromJson(Map<String, dynamic> json) =>
      _$ContextualAlertEntityFromJson(json);

  /// Color del indicador de riesgo para la UI
  int get riskColorValue => switch (riskLevel) {
        RiskLevel.critical => 0xFFFF1744,
        RiskLevel.high => 0xFFFF9100,
        RiskLevel.medium => 0xFFFFC107,
        RiskLevel.low => 0xFF00E676,
        RiskLevel.neutral => 0xFF90A4AE,
      };

  /// ¿Es una alerta que requiere atención inmediata?
  bool get isUrgent =>
      riskLevel == RiskLevel.critical || riskLevel == RiskLevel.high;
}
