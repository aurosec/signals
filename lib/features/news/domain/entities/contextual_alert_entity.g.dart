// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contextual_alert_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContextualAlertEntity _$ContextualAlertEntityFromJson(
  Map<String, dynamic> json,
) => _ContextualAlertEntity(
  eventId: json['eventId'] as String,
  signalId: json['signalId'] as String,
  pair: json['pair'] as String,
  direction: json['direction'] as String,
  riskLevel: $enumDecode(_$RiskLevelEnumMap, json['riskLevel']),
  headline: json['headline'] as String,
  detail: json['detail'] as String,
  recommendation: json['recommendation'] as String,
  generatedAt: DateTime.parse(json['generatedAt'] as String),
);

Map<String, dynamic> _$ContextualAlertEntityToJson(
  _ContextualAlertEntity instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'signalId': instance.signalId,
  'pair': instance.pair,
  'direction': instance.direction,
  'riskLevel': _$RiskLevelEnumMap[instance.riskLevel]!,
  'headline': instance.headline,
  'detail': instance.detail,
  'recommendation': instance.recommendation,
  'generatedAt': instance.generatedAt.toIso8601String(),
};

const _$RiskLevelEnumMap = {
  RiskLevel.critical: 'critical',
  RiskLevel.high: 'high',
  RiskLevel.medium: 'medium',
  RiskLevel.low: 'low',
  RiskLevel.neutral: 'neutral',
};
