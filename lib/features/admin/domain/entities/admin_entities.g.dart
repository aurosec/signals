// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_entities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TpFormLevel _$TpFormLevelFromJson(Map<String, dynamic> json) => _TpFormLevel(
  index: (json['index'] as num).toInt(),
  price: (json['price'] as num?)?.toDouble() ?? 0.0,
  percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$TpFormLevelToJson(_TpFormLevel instance) =>
    <String, dynamic>{
      'index': instance.index,
      'price': instance.price,
      'percentage': instance.percentage,
    };

_AdminSignalForm _$AdminSignalFormFromJson(Map<String, dynamic> json) =>
    _AdminSignalForm(
      pair: json['pair'] as String? ?? '',
      direction:
          $enumDecodeNullable(_$SignalDirectionEnumMap, json['direction']) ??
          SignalDirection.buy,
      market:
          $enumDecodeNullable(_$SignalMarketEnumMap, json['market']) ??
          SignalMarket.crypto,
      timeframe: json['timeframe'] as String? ?? 'h4',
      entryPrice: (json['entryPrice'] as num?)?.toDouble() ?? 0.0,
      stopLoss: (json['stopLoss'] as num?)?.toDouble() ?? 0.0,
      takeProfits:
          (json['takeProfits'] as List<dynamic>?)
              ?.map((e) => TpFormLevel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      isVip: json['isVip'] as bool? ?? false,
      analysis: json['analysis'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$AdminSignalFormToJson(_AdminSignalForm instance) =>
    <String, dynamic>{
      'pair': instance.pair,
      'direction': _$SignalDirectionEnumMap[instance.direction]!,
      'market': _$SignalMarketEnumMap[instance.market]!,
      'timeframe': instance.timeframe,
      'entryPrice': instance.entryPrice,
      'stopLoss': instance.stopLoss,
      'takeProfits': instance.takeProfits,
      'isVip': instance.isVip,
      'analysis': instance.analysis,
      'imageUrl': instance.imageUrl,
    };

const _$SignalDirectionEnumMap = {
  SignalDirection.buy: 'buy',
  SignalDirection.sell: 'sell',
};

const _$SignalMarketEnumMap = {
  SignalMarket.crypto: 'crypto',
  SignalMarket.forex: 'forex',
  SignalMarket.stocks: 'stocks',
  SignalMarket.commodities: 'commodities',
  SignalMarket.indices: 'indices',
};
