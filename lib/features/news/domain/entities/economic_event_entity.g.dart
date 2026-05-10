// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'economic_event_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EconomicEventEntity _$EconomicEventEntityFromJson(Map<String, dynamic> json) =>
    _EconomicEventEntity(
      id: json['id'] as String,
      title: json['title'] as String,
      country: json['country'] as String,
      currency: json['currency'] as String,
      impact: $enumDecode(_$ImpactLevelEnumMap, json['impact']),
      category: $enumDecode(_$EventCategoryEnumMap, json['category']),
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      source: json['source'] as String,
      isReleased: json['isReleased'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      forecast: json['forecast'] as String?,
      previous: json['previous'] as String?,
      actual: json['actual'] as String?,
      unit: json['unit'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$EconomicEventEntityToJson(
  _EconomicEventEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'country': instance.country,
  'currency': instance.currency,
  'impact': _$ImpactLevelEnumMap[instance.impact]!,
  'category': _$EventCategoryEnumMap[instance.category]!,
  'scheduledAt': instance.scheduledAt.toIso8601String(),
  'source': instance.source,
  'isReleased': instance.isReleased,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'forecast': instance.forecast,
  'previous': instance.previous,
  'actual': instance.actual,
  'unit': instance.unit,
  'description': instance.description,
};

const _$ImpactLevelEnumMap = {
  ImpactLevel.low: 'low',
  ImpactLevel.medium: 'medium',
  ImpactLevel.high: 'high',
};

const _$EventCategoryEnumMap = {
  EventCategory.interestRate: 'interestRate',
  EventCategory.inflation: 'inflation',
  EventCategory.employment: 'employment',
  EventCategory.growth: 'growth',
  EventCategory.manufacturing: 'manufacturing',
  EventCategory.housing: 'housing',
  EventCategory.trade: 'trade',
  EventCategory.consumer: 'consumer',
  EventCategory.speech: 'speech',
  EventCategory.other: 'other',
};
