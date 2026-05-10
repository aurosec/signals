// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'signal_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TakeProfitLevel {

 int get index;// 1, 2, 3...
 double get price; double get percentage;// % de ganancia
 bool get isHit; DateTime? get hitAt;
/// Create a copy of TakeProfitLevel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TakeProfitLevelCopyWith<TakeProfitLevel> get copyWith => _$TakeProfitLevelCopyWithImpl<TakeProfitLevel>(this as TakeProfitLevel, _$identity);

  /// Serializes this TakeProfitLevel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TakeProfitLevel&&(identical(other.index, index) || other.index == index)&&(identical(other.price, price) || other.price == price)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.isHit, isHit) || other.isHit == isHit)&&(identical(other.hitAt, hitAt) || other.hitAt == hitAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,price,percentage,isHit,hitAt);

@override
String toString() {
  return 'TakeProfitLevel(index: $index, price: $price, percentage: $percentage, isHit: $isHit, hitAt: $hitAt)';
}


}

/// @nodoc
abstract mixin class $TakeProfitLevelCopyWith<$Res>  {
  factory $TakeProfitLevelCopyWith(TakeProfitLevel value, $Res Function(TakeProfitLevel) _then) = _$TakeProfitLevelCopyWithImpl;
@useResult
$Res call({
 int index, double price, double percentage, bool isHit, DateTime? hitAt
});




}
/// @nodoc
class _$TakeProfitLevelCopyWithImpl<$Res>
    implements $TakeProfitLevelCopyWith<$Res> {
  _$TakeProfitLevelCopyWithImpl(this._self, this._then);

  final TakeProfitLevel _self;
  final $Res Function(TakeProfitLevel) _then;

/// Create a copy of TakeProfitLevel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? price = null,Object? percentage = null,Object? isHit = null,Object? hitAt = freezed,}) {
  return _then(_self.copyWith(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,percentage: null == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as double,isHit: null == isHit ? _self.isHit : isHit // ignore: cast_nullable_to_non_nullable
as bool,hitAt: freezed == hitAt ? _self.hitAt : hitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TakeProfitLevel].
extension TakeProfitLevelPatterns on TakeProfitLevel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TakeProfitLevel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TakeProfitLevel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TakeProfitLevel value)  $default,){
final _that = this;
switch (_that) {
case _TakeProfitLevel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TakeProfitLevel value)?  $default,){
final _that = this;
switch (_that) {
case _TakeProfitLevel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int index,  double price,  double percentage,  bool isHit,  DateTime? hitAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TakeProfitLevel() when $default != null:
return $default(_that.index,_that.price,_that.percentage,_that.isHit,_that.hitAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int index,  double price,  double percentage,  bool isHit,  DateTime? hitAt)  $default,) {final _that = this;
switch (_that) {
case _TakeProfitLevel():
return $default(_that.index,_that.price,_that.percentage,_that.isHit,_that.hitAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int index,  double price,  double percentage,  bool isHit,  DateTime? hitAt)?  $default,) {final _that = this;
switch (_that) {
case _TakeProfitLevel() when $default != null:
return $default(_that.index,_that.price,_that.percentage,_that.isHit,_that.hitAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TakeProfitLevel implements TakeProfitLevel {
  const _TakeProfitLevel({required this.index, required this.price, required this.percentage, this.isHit = false, this.hitAt});
  factory _TakeProfitLevel.fromJson(Map<String, dynamic> json) => _$TakeProfitLevelFromJson(json);

@override final  int index;
// 1, 2, 3...
@override final  double price;
@override final  double percentage;
// % de ganancia
@override@JsonKey() final  bool isHit;
@override final  DateTime? hitAt;

/// Create a copy of TakeProfitLevel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TakeProfitLevelCopyWith<_TakeProfitLevel> get copyWith => __$TakeProfitLevelCopyWithImpl<_TakeProfitLevel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TakeProfitLevelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TakeProfitLevel&&(identical(other.index, index) || other.index == index)&&(identical(other.price, price) || other.price == price)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.isHit, isHit) || other.isHit == isHit)&&(identical(other.hitAt, hitAt) || other.hitAt == hitAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,price,percentage,isHit,hitAt);

@override
String toString() {
  return 'TakeProfitLevel(index: $index, price: $price, percentage: $percentage, isHit: $isHit, hitAt: $hitAt)';
}


}

/// @nodoc
abstract mixin class _$TakeProfitLevelCopyWith<$Res> implements $TakeProfitLevelCopyWith<$Res> {
  factory _$TakeProfitLevelCopyWith(_TakeProfitLevel value, $Res Function(_TakeProfitLevel) _then) = __$TakeProfitLevelCopyWithImpl;
@override @useResult
$Res call({
 int index, double price, double percentage, bool isHit, DateTime? hitAt
});




}
/// @nodoc
class __$TakeProfitLevelCopyWithImpl<$Res>
    implements _$TakeProfitLevelCopyWith<$Res> {
  __$TakeProfitLevelCopyWithImpl(this._self, this._then);

  final _TakeProfitLevel _self;
  final $Res Function(_TakeProfitLevel) _then;

/// Create a copy of TakeProfitLevel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = null,Object? price = null,Object? percentage = null,Object? isHit = null,Object? hitAt = freezed,}) {
  return _then(_TakeProfitLevel(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,percentage: null == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as double,isHit: null == isHit ? _self.isHit : isHit // ignore: cast_nullable_to_non_nullable
as bool,hitAt: freezed == hitAt ? _self.hitAt : hitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$SignalEntity {

 String get id; String get pair;// "BTC/USDT", "EUR/USD"
 SignalDirection get direction; SignalStatus get status; SignalMarket get market; SignalTimeframe get timeframe; double get entryPrice; double get stopLoss; List<TakeProfitLevel> get takeProfits; bool get isVip;// Si requiere VIP para ver detalles
 DateTime get createdAt; String? get analysis;// Análisis técnico del admin
 String? get imageUrl;// Chart screenshot opcional
 double? get currentPrice;// Precio actual (actualizado por stream)
 DateTime? get activatedAt; DateTime? get closedAt; String? get closedBy;// "tp1", "tp2", "sl", "admin"
// Metadata de rendimiento
 double get riskRewardRatio; int get followersCount; double? get result; double? get closedAtPrice; int get version;
/// Create a copy of SignalEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignalEntityCopyWith<SignalEntity> get copyWith => _$SignalEntityCopyWithImpl<SignalEntity>(this as SignalEntity, _$identity);

  /// Serializes this SignalEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignalEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.pair, pair) || other.pair == pair)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.status, status) || other.status == status)&&(identical(other.market, market) || other.market == market)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.entryPrice, entryPrice) || other.entryPrice == entryPrice)&&(identical(other.stopLoss, stopLoss) || other.stopLoss == stopLoss)&&const DeepCollectionEquality().equals(other.takeProfits, takeProfits)&&(identical(other.isVip, isVip) || other.isVip == isVip)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.currentPrice, currentPrice) || other.currentPrice == currentPrice)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.riskRewardRatio, riskRewardRatio) || other.riskRewardRatio == riskRewardRatio)&&(identical(other.followersCount, followersCount) || other.followersCount == followersCount)&&(identical(other.result, result) || other.result == result)&&(identical(other.closedAtPrice, closedAtPrice) || other.closedAtPrice == closedAtPrice)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,pair,direction,status,market,timeframe,entryPrice,stopLoss,const DeepCollectionEquality().hash(takeProfits),isVip,createdAt,analysis,imageUrl,currentPrice,activatedAt,closedAt,closedBy,riskRewardRatio,followersCount,result,closedAtPrice,version]);

@override
String toString() {
  return 'SignalEntity(id: $id, pair: $pair, direction: $direction, status: $status, market: $market, timeframe: $timeframe, entryPrice: $entryPrice, stopLoss: $stopLoss, takeProfits: $takeProfits, isVip: $isVip, createdAt: $createdAt, analysis: $analysis, imageUrl: $imageUrl, currentPrice: $currentPrice, activatedAt: $activatedAt, closedAt: $closedAt, closedBy: $closedBy, riskRewardRatio: $riskRewardRatio, followersCount: $followersCount, result: $result, closedAtPrice: $closedAtPrice, version: $version)';
}


}

/// @nodoc
abstract mixin class $SignalEntityCopyWith<$Res>  {
  factory $SignalEntityCopyWith(SignalEntity value, $Res Function(SignalEntity) _then) = _$SignalEntityCopyWithImpl;
@useResult
$Res call({
 String id, String pair, SignalDirection direction, SignalStatus status, SignalMarket market, SignalTimeframe timeframe, double entryPrice, double stopLoss, List<TakeProfitLevel> takeProfits, bool isVip, DateTime createdAt, String? analysis, String? imageUrl, double? currentPrice, DateTime? activatedAt, DateTime? closedAt, String? closedBy, double riskRewardRatio, int followersCount, double? result, double? closedAtPrice, int version
});




}
/// @nodoc
class _$SignalEntityCopyWithImpl<$Res>
    implements $SignalEntityCopyWith<$Res> {
  _$SignalEntityCopyWithImpl(this._self, this._then);

  final SignalEntity _self;
  final $Res Function(SignalEntity) _then;

/// Create a copy of SignalEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? pair = null,Object? direction = null,Object? status = null,Object? market = null,Object? timeframe = null,Object? entryPrice = null,Object? stopLoss = null,Object? takeProfits = null,Object? isVip = null,Object? createdAt = null,Object? analysis = freezed,Object? imageUrl = freezed,Object? currentPrice = freezed,Object? activatedAt = freezed,Object? closedAt = freezed,Object? closedBy = freezed,Object? riskRewardRatio = null,Object? followersCount = null,Object? result = freezed,Object? closedAtPrice = freezed,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pair: null == pair ? _self.pair : pair // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as SignalDirection,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SignalStatus,market: null == market ? _self.market : market // ignore: cast_nullable_to_non_nullable
as SignalMarket,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as SignalTimeframe,entryPrice: null == entryPrice ? _self.entryPrice : entryPrice // ignore: cast_nullable_to_non_nullable
as double,stopLoss: null == stopLoss ? _self.stopLoss : stopLoss // ignore: cast_nullable_to_non_nullable
as double,takeProfits: null == takeProfits ? _self.takeProfits : takeProfits // ignore: cast_nullable_to_non_nullable
as List<TakeProfitLevel>,isVip: null == isVip ? _self.isVip : isVip // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,analysis: freezed == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,currentPrice: freezed == currentPrice ? _self.currentPrice : currentPrice // ignore: cast_nullable_to_non_nullable
as double?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String?,riskRewardRatio: null == riskRewardRatio ? _self.riskRewardRatio : riskRewardRatio // ignore: cast_nullable_to_non_nullable
as double,followersCount: null == followersCount ? _self.followersCount : followersCount // ignore: cast_nullable_to_non_nullable
as int,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as double?,closedAtPrice: freezed == closedAtPrice ? _self.closedAtPrice : closedAtPrice // ignore: cast_nullable_to_non_nullable
as double?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SignalEntity].
extension SignalEntityPatterns on SignalEntity {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignalEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignalEntity() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignalEntity value)  $default,){
final _that = this;
switch (_that) {
case _SignalEntity():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignalEntity value)?  $default,){
final _that = this;
switch (_that) {
case _SignalEntity() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String pair,  SignalDirection direction,  SignalStatus status,  SignalMarket market,  SignalTimeframe timeframe,  double entryPrice,  double stopLoss,  List<TakeProfitLevel> takeProfits,  bool isVip,  DateTime createdAt,  String? analysis,  String? imageUrl,  double? currentPrice,  DateTime? activatedAt,  DateTime? closedAt,  String? closedBy,  double riskRewardRatio,  int followersCount,  double? result,  double? closedAtPrice,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignalEntity() when $default != null:
return $default(_that.id,_that.pair,_that.direction,_that.status,_that.market,_that.timeframe,_that.entryPrice,_that.stopLoss,_that.takeProfits,_that.isVip,_that.createdAt,_that.analysis,_that.imageUrl,_that.currentPrice,_that.activatedAt,_that.closedAt,_that.closedBy,_that.riskRewardRatio,_that.followersCount,_that.result,_that.closedAtPrice,_that.version);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String pair,  SignalDirection direction,  SignalStatus status,  SignalMarket market,  SignalTimeframe timeframe,  double entryPrice,  double stopLoss,  List<TakeProfitLevel> takeProfits,  bool isVip,  DateTime createdAt,  String? analysis,  String? imageUrl,  double? currentPrice,  DateTime? activatedAt,  DateTime? closedAt,  String? closedBy,  double riskRewardRatio,  int followersCount,  double? result,  double? closedAtPrice,  int version)  $default,) {final _that = this;
switch (_that) {
case _SignalEntity():
return $default(_that.id,_that.pair,_that.direction,_that.status,_that.market,_that.timeframe,_that.entryPrice,_that.stopLoss,_that.takeProfits,_that.isVip,_that.createdAt,_that.analysis,_that.imageUrl,_that.currentPrice,_that.activatedAt,_that.closedAt,_that.closedBy,_that.riskRewardRatio,_that.followersCount,_that.result,_that.closedAtPrice,_that.version);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String pair,  SignalDirection direction,  SignalStatus status,  SignalMarket market,  SignalTimeframe timeframe,  double entryPrice,  double stopLoss,  List<TakeProfitLevel> takeProfits,  bool isVip,  DateTime createdAt,  String? analysis,  String? imageUrl,  double? currentPrice,  DateTime? activatedAt,  DateTime? closedAt,  String? closedBy,  double riskRewardRatio,  int followersCount,  double? result,  double? closedAtPrice,  int version)?  $default,) {final _that = this;
switch (_that) {
case _SignalEntity() when $default != null:
return $default(_that.id,_that.pair,_that.direction,_that.status,_that.market,_that.timeframe,_that.entryPrice,_that.stopLoss,_that.takeProfits,_that.isVip,_that.createdAt,_that.analysis,_that.imageUrl,_that.currentPrice,_that.activatedAt,_that.closedAt,_that.closedBy,_that.riskRewardRatio,_that.followersCount,_that.result,_that.closedAtPrice,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SignalEntity extends SignalEntity {
  const _SignalEntity({required this.id, required this.pair, required this.direction, required this.status, required this.market, required this.timeframe, required this.entryPrice, required this.stopLoss, required final  List<TakeProfitLevel> takeProfits, required this.isVip, required this.createdAt, this.analysis, this.imageUrl, this.currentPrice, this.activatedAt, this.closedAt, this.closedBy, this.riskRewardRatio = 0.0, this.followersCount = 0, this.result, this.closedAtPrice, this.version = 0}): _takeProfits = takeProfits,super._();
  factory _SignalEntity.fromJson(Map<String, dynamic> json) => _$SignalEntityFromJson(json);

@override final  String id;
@override final  String pair;
// "BTC/USDT", "EUR/USD"
@override final  SignalDirection direction;
@override final  SignalStatus status;
@override final  SignalMarket market;
@override final  SignalTimeframe timeframe;
@override final  double entryPrice;
@override final  double stopLoss;
 final  List<TakeProfitLevel> _takeProfits;
@override List<TakeProfitLevel> get takeProfits {
  if (_takeProfits is EqualUnmodifiableListView) return _takeProfits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_takeProfits);
}

@override final  bool isVip;
// Si requiere VIP para ver detalles
@override final  DateTime createdAt;
@override final  String? analysis;
// Análisis técnico del admin
@override final  String? imageUrl;
// Chart screenshot opcional
@override final  double? currentPrice;
// Precio actual (actualizado por stream)
@override final  DateTime? activatedAt;
@override final  DateTime? closedAt;
@override final  String? closedBy;
// "tp1", "tp2", "sl", "admin"
// Metadata de rendimiento
@override@JsonKey() final  double riskRewardRatio;
@override@JsonKey() final  int followersCount;
@override final  double? result;
@override final  double? closedAtPrice;
@override@JsonKey() final  int version;

/// Create a copy of SignalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignalEntityCopyWith<_SignalEntity> get copyWith => __$SignalEntityCopyWithImpl<_SignalEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SignalEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignalEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.pair, pair) || other.pair == pair)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.status, status) || other.status == status)&&(identical(other.market, market) || other.market == market)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.entryPrice, entryPrice) || other.entryPrice == entryPrice)&&(identical(other.stopLoss, stopLoss) || other.stopLoss == stopLoss)&&const DeepCollectionEquality().equals(other._takeProfits, _takeProfits)&&(identical(other.isVip, isVip) || other.isVip == isVip)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.currentPrice, currentPrice) || other.currentPrice == currentPrice)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.riskRewardRatio, riskRewardRatio) || other.riskRewardRatio == riskRewardRatio)&&(identical(other.followersCount, followersCount) || other.followersCount == followersCount)&&(identical(other.result, result) || other.result == result)&&(identical(other.closedAtPrice, closedAtPrice) || other.closedAtPrice == closedAtPrice)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,pair,direction,status,market,timeframe,entryPrice,stopLoss,const DeepCollectionEquality().hash(_takeProfits),isVip,createdAt,analysis,imageUrl,currentPrice,activatedAt,closedAt,closedBy,riskRewardRatio,followersCount,result,closedAtPrice,version]);

@override
String toString() {
  return 'SignalEntity(id: $id, pair: $pair, direction: $direction, status: $status, market: $market, timeframe: $timeframe, entryPrice: $entryPrice, stopLoss: $stopLoss, takeProfits: $takeProfits, isVip: $isVip, createdAt: $createdAt, analysis: $analysis, imageUrl: $imageUrl, currentPrice: $currentPrice, activatedAt: $activatedAt, closedAt: $closedAt, closedBy: $closedBy, riskRewardRatio: $riskRewardRatio, followersCount: $followersCount, result: $result, closedAtPrice: $closedAtPrice, version: $version)';
}


}

/// @nodoc
abstract mixin class _$SignalEntityCopyWith<$Res> implements $SignalEntityCopyWith<$Res> {
  factory _$SignalEntityCopyWith(_SignalEntity value, $Res Function(_SignalEntity) _then) = __$SignalEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String pair, SignalDirection direction, SignalStatus status, SignalMarket market, SignalTimeframe timeframe, double entryPrice, double stopLoss, List<TakeProfitLevel> takeProfits, bool isVip, DateTime createdAt, String? analysis, String? imageUrl, double? currentPrice, DateTime? activatedAt, DateTime? closedAt, String? closedBy, double riskRewardRatio, int followersCount, double? result, double? closedAtPrice, int version
});




}
/// @nodoc
class __$SignalEntityCopyWithImpl<$Res>
    implements _$SignalEntityCopyWith<$Res> {
  __$SignalEntityCopyWithImpl(this._self, this._then);

  final _SignalEntity _self;
  final $Res Function(_SignalEntity) _then;

/// Create a copy of SignalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? pair = null,Object? direction = null,Object? status = null,Object? market = null,Object? timeframe = null,Object? entryPrice = null,Object? stopLoss = null,Object? takeProfits = null,Object? isVip = null,Object? createdAt = null,Object? analysis = freezed,Object? imageUrl = freezed,Object? currentPrice = freezed,Object? activatedAt = freezed,Object? closedAt = freezed,Object? closedBy = freezed,Object? riskRewardRatio = null,Object? followersCount = null,Object? result = freezed,Object? closedAtPrice = freezed,Object? version = null,}) {
  return _then(_SignalEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pair: null == pair ? _self.pair : pair // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as SignalDirection,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SignalStatus,market: null == market ? _self.market : market // ignore: cast_nullable_to_non_nullable
as SignalMarket,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as SignalTimeframe,entryPrice: null == entryPrice ? _self.entryPrice : entryPrice // ignore: cast_nullable_to_non_nullable
as double,stopLoss: null == stopLoss ? _self.stopLoss : stopLoss // ignore: cast_nullable_to_non_nullable
as double,takeProfits: null == takeProfits ? _self._takeProfits : takeProfits // ignore: cast_nullable_to_non_nullable
as List<TakeProfitLevel>,isVip: null == isVip ? _self.isVip : isVip // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,analysis: freezed == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,currentPrice: freezed == currentPrice ? _self.currentPrice : currentPrice // ignore: cast_nullable_to_non_nullable
as double?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String?,riskRewardRatio: null == riskRewardRatio ? _self.riskRewardRatio : riskRewardRatio // ignore: cast_nullable_to_non_nullable
as double,followersCount: null == followersCount ? _self.followersCount : followersCount // ignore: cast_nullable_to_non_nullable
as int,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as double?,closedAtPrice: freezed == closedAtPrice ? _self.closedAtPrice : closedAtPrice // ignore: cast_nullable_to_non_nullable
as double?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
