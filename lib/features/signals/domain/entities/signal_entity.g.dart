// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signal_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TakeProfitLevel _$TakeProfitLevelFromJson(Map<String, dynamic> json) =>
    _TakeProfitLevel(
      index: (json['index'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      percentage: (json['percentage'] as num).toDouble(),
      isHit: json['isHit'] as bool? ?? false,
      hitAt: json['hitAt'] == null
          ? null
          : DateTime.parse(json['hitAt'] as String),
    );

Map<String, dynamic> _$TakeProfitLevelToJson(_TakeProfitLevel instance) =>
    <String, dynamic>{
      'index': instance.index,
      'price': instance.price,
      'percentage': instance.percentage,
      'isHit': instance.isHit,
      'hitAt': instance.hitAt?.toIso8601String(),
    };

_SignalEntity _$SignalEntityFromJson(Map<String, dynamic> json) =>
    _SignalEntity(
      id: json['id'] as String,
      pair: json['pair'] as String,
      direction: $enumDecode(_$SignalDirectionEnumMap, json['direction']),
      status: $enumDecode(_$SignalStatusEnumMap, json['status']),
      market: $enumDecode(_$SignalMarketEnumMap, json['market']),
      timeframe: $enumDecode(_$SignalTimeframeEnumMap, json['timeframe']),
      entryPrice: (json['entryPrice'] as num).toDouble(),
      stopLoss: (json['stopLoss'] as num).toDouble(),
      takeProfits: (json['takeProfits'] as List<dynamic>)
          .map((e) => TakeProfitLevel.fromJson(e as Map<String, dynamic>))
          .toList(),
      isVip: json['isVip'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      analysis: json['analysis'] as String?,
      imageUrl: json['imageUrl'] as String?,
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
      activatedAt: json['activatedAt'] == null
          ? null
          : DateTime.parse(json['activatedAt'] as String),
      closedAt: json['closedAt'] == null
          ? null
          : DateTime.parse(json['closedAt'] as String),
      closedBy: json['closedBy'] as String?,
      riskRewardRatio: (json['riskRewardRatio'] as num?)?.toDouble() ?? 0.0,
      followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,
      result: (json['result'] as num?)?.toDouble(),
      closedAtPrice: (json['closedAtPrice'] as num?)?.toDouble(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$SignalEntityToJson(_SignalEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pair': instance.pair,
      'direction': _$SignalDirectionEnumMap[instance.direction]!,
      'status': _$SignalStatusEnumMap[instance.status]!,
      'market': _$SignalMarketEnumMap[instance.market]!,
      'timeframe': _$SignalTimeframeEnumMap[instance.timeframe]!,
      'entryPrice': instance.entryPrice,
      'stopLoss': instance.stopLoss,
      'takeProfits': instance.takeProfits,
      'isVip': instance.isVip,
      'createdAt': instance.createdAt.toIso8601String(),
      'analysis': instance.analysis,
      'imageUrl': instance.imageUrl,
      'currentPrice': instance.currentPrice,
      'activatedAt': instance.activatedAt?.toIso8601String(),
      'closedAt': instance.closedAt?.toIso8601String(),
      'closedBy': instance.closedBy,
      'riskRewardRatio': instance.riskRewardRatio,
      'followersCount': instance.followersCount,
      'result': instance.result,
      'closedAtPrice': instance.closedAtPrice,
      'version': instance.version,
    };

const _$SignalDirectionEnumMap = {
  SignalDirection.buy: 'buy',
  SignalDirection.sell: 'sell',
};

const _$SignalStatusEnumMap = {
  SignalStatus.pending: 'pending',
  SignalStatus.active: 'active',
  SignalStatus.tp1Hit: 'tp1Hit',
  SignalStatus.tp2Hit: 'tp2Hit',
  SignalStatus.tp3Hit: 'tp3Hit',
  SignalStatus.fullTarget: 'fullTarget',
  SignalStatus.closedProfit: 'closedProfit',
  SignalStatus.closedLoss: 'closedLoss',
  SignalStatus.stopLoss: 'stopLoss',
  SignalStatus.cancelled: 'cancelled',
  SignalStatus.expired: 'expired',
};

const _$SignalMarketEnumMap = {
  SignalMarket.crypto: 'crypto',
  SignalMarket.forex: 'forex',
  SignalMarket.stocks: 'stocks',
  SignalMarket.commodities: 'commodities',
  SignalMarket.indices: 'indices',
};

const _$SignalTimeframeEnumMap = {
  SignalTimeframe.m1: 'm1',
  SignalTimeframe.m5: 'm5',
  SignalTimeframe.m15: 'm15',
  SignalTimeframe.m30: 'm30',
  SignalTimeframe.h1: 'h1',
  SignalTimeframe.h4: 'h4',
  SignalTimeframe.h8: 'h8',
  SignalTimeframe.d1: 'd1',
  SignalTimeframe.w1: 'w1',
};
