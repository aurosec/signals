// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TpFormLevel {

 int get index; double get price; double get percentage;
/// Create a copy of TpFormLevel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TpFormLevelCopyWith<TpFormLevel> get copyWith => _$TpFormLevelCopyWithImpl<TpFormLevel>(this as TpFormLevel, _$identity);

  /// Serializes this TpFormLevel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TpFormLevel&&(identical(other.index, index) || other.index == index)&&(identical(other.price, price) || other.price == price)&&(identical(other.percentage, percentage) || other.percentage == percentage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,price,percentage);

@override
String toString() {
  return 'TpFormLevel(index: $index, price: $price, percentage: $percentage)';
}


}

/// @nodoc
abstract mixin class $TpFormLevelCopyWith<$Res>  {
  factory $TpFormLevelCopyWith(TpFormLevel value, $Res Function(TpFormLevel) _then) = _$TpFormLevelCopyWithImpl;
@useResult
$Res call({
 int index, double price, double percentage
});




}
/// @nodoc
class _$TpFormLevelCopyWithImpl<$Res>
    implements $TpFormLevelCopyWith<$Res> {
  _$TpFormLevelCopyWithImpl(this._self, this._then);

  final TpFormLevel _self;
  final $Res Function(TpFormLevel) _then;

/// Create a copy of TpFormLevel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? price = null,Object? percentage = null,}) {
  return _then(_self.copyWith(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,percentage: null == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TpFormLevel].
extension TpFormLevelPatterns on TpFormLevel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TpFormLevel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TpFormLevel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TpFormLevel value)  $default,){
final _that = this;
switch (_that) {
case _TpFormLevel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TpFormLevel value)?  $default,){
final _that = this;
switch (_that) {
case _TpFormLevel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int index,  double price,  double percentage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TpFormLevel() when $default != null:
return $default(_that.index,_that.price,_that.percentage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int index,  double price,  double percentage)  $default,) {final _that = this;
switch (_that) {
case _TpFormLevel():
return $default(_that.index,_that.price,_that.percentage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int index,  double price,  double percentage)?  $default,) {final _that = this;
switch (_that) {
case _TpFormLevel() when $default != null:
return $default(_that.index,_that.price,_that.percentage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TpFormLevel implements TpFormLevel {
  const _TpFormLevel({required this.index, this.price = 0.0, this.percentage = 0.0});
  factory _TpFormLevel.fromJson(Map<String, dynamic> json) => _$TpFormLevelFromJson(json);

@override final  int index;
@override@JsonKey() final  double price;
@override@JsonKey() final  double percentage;

/// Create a copy of TpFormLevel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TpFormLevelCopyWith<_TpFormLevel> get copyWith => __$TpFormLevelCopyWithImpl<_TpFormLevel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TpFormLevelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TpFormLevel&&(identical(other.index, index) || other.index == index)&&(identical(other.price, price) || other.price == price)&&(identical(other.percentage, percentage) || other.percentage == percentage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,price,percentage);

@override
String toString() {
  return 'TpFormLevel(index: $index, price: $price, percentage: $percentage)';
}


}

/// @nodoc
abstract mixin class _$TpFormLevelCopyWith<$Res> implements $TpFormLevelCopyWith<$Res> {
  factory _$TpFormLevelCopyWith(_TpFormLevel value, $Res Function(_TpFormLevel) _then) = __$TpFormLevelCopyWithImpl;
@override @useResult
$Res call({
 int index, double price, double percentage
});




}
/// @nodoc
class __$TpFormLevelCopyWithImpl<$Res>
    implements _$TpFormLevelCopyWith<$Res> {
  __$TpFormLevelCopyWithImpl(this._self, this._then);

  final _TpFormLevel _self;
  final $Res Function(_TpFormLevel) _then;

/// Create a copy of TpFormLevel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = null,Object? price = null,Object? percentage = null,}) {
  return _then(_TpFormLevel(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,percentage: null == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$AdminSignalForm {

 String get pair; SignalDirection get direction; SignalMarket get market; String get timeframe; double get entryPrice; double get stopLoss; List<TpFormLevel> get takeProfits; bool get isVip; String get analysis; String? get imageUrl;
/// Create a copy of AdminSignalForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminSignalFormCopyWith<AdminSignalForm> get copyWith => _$AdminSignalFormCopyWithImpl<AdminSignalForm>(this as AdminSignalForm, _$identity);

  /// Serializes this AdminSignalForm to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSignalForm&&(identical(other.pair, pair) || other.pair == pair)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.market, market) || other.market == market)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.entryPrice, entryPrice) || other.entryPrice == entryPrice)&&(identical(other.stopLoss, stopLoss) || other.stopLoss == stopLoss)&&const DeepCollectionEquality().equals(other.takeProfits, takeProfits)&&(identical(other.isVip, isVip) || other.isVip == isVip)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pair,direction,market,timeframe,entryPrice,stopLoss,const DeepCollectionEquality().hash(takeProfits),isVip,analysis,imageUrl);

@override
String toString() {
  return 'AdminSignalForm(pair: $pair, direction: $direction, market: $market, timeframe: $timeframe, entryPrice: $entryPrice, stopLoss: $stopLoss, takeProfits: $takeProfits, isVip: $isVip, analysis: $analysis, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $AdminSignalFormCopyWith<$Res>  {
  factory $AdminSignalFormCopyWith(AdminSignalForm value, $Res Function(AdminSignalForm) _then) = _$AdminSignalFormCopyWithImpl;
@useResult
$Res call({
 String pair, SignalDirection direction, SignalMarket market, String timeframe, double entryPrice, double stopLoss, List<TpFormLevel> takeProfits, bool isVip, String analysis, String? imageUrl
});




}
/// @nodoc
class _$AdminSignalFormCopyWithImpl<$Res>
    implements $AdminSignalFormCopyWith<$Res> {
  _$AdminSignalFormCopyWithImpl(this._self, this._then);

  final AdminSignalForm _self;
  final $Res Function(AdminSignalForm) _then;

/// Create a copy of AdminSignalForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pair = null,Object? direction = null,Object? market = null,Object? timeframe = null,Object? entryPrice = null,Object? stopLoss = null,Object? takeProfits = null,Object? isVip = null,Object? analysis = null,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
pair: null == pair ? _self.pair : pair // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as SignalDirection,market: null == market ? _self.market : market // ignore: cast_nullable_to_non_nullable
as SignalMarket,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as String,entryPrice: null == entryPrice ? _self.entryPrice : entryPrice // ignore: cast_nullable_to_non_nullable
as double,stopLoss: null == stopLoss ? _self.stopLoss : stopLoss // ignore: cast_nullable_to_non_nullable
as double,takeProfits: null == takeProfits ? _self.takeProfits : takeProfits // ignore: cast_nullable_to_non_nullable
as List<TpFormLevel>,isVip: null == isVip ? _self.isVip : isVip // ignore: cast_nullable_to_non_nullable
as bool,analysis: null == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminSignalForm].
extension AdminSignalFormPatterns on AdminSignalForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminSignalForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminSignalForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminSignalForm value)  $default,){
final _that = this;
switch (_that) {
case _AdminSignalForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminSignalForm value)?  $default,){
final _that = this;
switch (_that) {
case _AdminSignalForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pair,  SignalDirection direction,  SignalMarket market,  String timeframe,  double entryPrice,  double stopLoss,  List<TpFormLevel> takeProfits,  bool isVip,  String analysis,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminSignalForm() when $default != null:
return $default(_that.pair,_that.direction,_that.market,_that.timeframe,_that.entryPrice,_that.stopLoss,_that.takeProfits,_that.isVip,_that.analysis,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pair,  SignalDirection direction,  SignalMarket market,  String timeframe,  double entryPrice,  double stopLoss,  List<TpFormLevel> takeProfits,  bool isVip,  String analysis,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _AdminSignalForm():
return $default(_that.pair,_that.direction,_that.market,_that.timeframe,_that.entryPrice,_that.stopLoss,_that.takeProfits,_that.isVip,_that.analysis,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pair,  SignalDirection direction,  SignalMarket market,  String timeframe,  double entryPrice,  double stopLoss,  List<TpFormLevel> takeProfits,  bool isVip,  String analysis,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _AdminSignalForm() when $default != null:
return $default(_that.pair,_that.direction,_that.market,_that.timeframe,_that.entryPrice,_that.stopLoss,_that.takeProfits,_that.isVip,_that.analysis,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminSignalForm extends AdminSignalForm {
  const _AdminSignalForm({this.pair = '', this.direction = SignalDirection.buy, this.market = SignalMarket.crypto, this.timeframe = 'h4', this.entryPrice = 0.0, this.stopLoss = 0.0, final  List<TpFormLevel> takeProfits = const [], this.isVip = false, this.analysis = '', this.imageUrl}): _takeProfits = takeProfits,super._();
  factory _AdminSignalForm.fromJson(Map<String, dynamic> json) => _$AdminSignalFormFromJson(json);

@override@JsonKey() final  String pair;
@override@JsonKey() final  SignalDirection direction;
@override@JsonKey() final  SignalMarket market;
@override@JsonKey() final  String timeframe;
@override@JsonKey() final  double entryPrice;
@override@JsonKey() final  double stopLoss;
 final  List<TpFormLevel> _takeProfits;
@override@JsonKey() List<TpFormLevel> get takeProfits {
  if (_takeProfits is EqualUnmodifiableListView) return _takeProfits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_takeProfits);
}

@override@JsonKey() final  bool isVip;
@override@JsonKey() final  String analysis;
@override final  String? imageUrl;

/// Create a copy of AdminSignalForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminSignalFormCopyWith<_AdminSignalForm> get copyWith => __$AdminSignalFormCopyWithImpl<_AdminSignalForm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminSignalFormToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminSignalForm&&(identical(other.pair, pair) || other.pair == pair)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.market, market) || other.market == market)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.entryPrice, entryPrice) || other.entryPrice == entryPrice)&&(identical(other.stopLoss, stopLoss) || other.stopLoss == stopLoss)&&const DeepCollectionEquality().equals(other._takeProfits, _takeProfits)&&(identical(other.isVip, isVip) || other.isVip == isVip)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pair,direction,market,timeframe,entryPrice,stopLoss,const DeepCollectionEquality().hash(_takeProfits),isVip,analysis,imageUrl);

@override
String toString() {
  return 'AdminSignalForm(pair: $pair, direction: $direction, market: $market, timeframe: $timeframe, entryPrice: $entryPrice, stopLoss: $stopLoss, takeProfits: $takeProfits, isVip: $isVip, analysis: $analysis, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$AdminSignalFormCopyWith<$Res> implements $AdminSignalFormCopyWith<$Res> {
  factory _$AdminSignalFormCopyWith(_AdminSignalForm value, $Res Function(_AdminSignalForm) _then) = __$AdminSignalFormCopyWithImpl;
@override @useResult
$Res call({
 String pair, SignalDirection direction, SignalMarket market, String timeframe, double entryPrice, double stopLoss, List<TpFormLevel> takeProfits, bool isVip, String analysis, String? imageUrl
});




}
/// @nodoc
class __$AdminSignalFormCopyWithImpl<$Res>
    implements _$AdminSignalFormCopyWith<$Res> {
  __$AdminSignalFormCopyWithImpl(this._self, this._then);

  final _AdminSignalForm _self;
  final $Res Function(_AdminSignalForm) _then;

/// Create a copy of AdminSignalForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pair = null,Object? direction = null,Object? market = null,Object? timeframe = null,Object? entryPrice = null,Object? stopLoss = null,Object? takeProfits = null,Object? isVip = null,Object? analysis = null,Object? imageUrl = freezed,}) {
  return _then(_AdminSignalForm(
pair: null == pair ? _self.pair : pair // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as SignalDirection,market: null == market ? _self.market : market // ignore: cast_nullable_to_non_nullable
as SignalMarket,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as String,entryPrice: null == entryPrice ? _self.entryPrice : entryPrice // ignore: cast_nullable_to_non_nullable
as double,stopLoss: null == stopLoss ? _self.stopLoss : stopLoss // ignore: cast_nullable_to_non_nullable
as double,takeProfits: null == takeProfits ? _self._takeProfits : takeProfits // ignore: cast_nullable_to_non_nullable
as List<TpFormLevel>,isVip: null == isVip ? _self.isVip : isVip // ignore: cast_nullable_to_non_nullable
as bool,analysis: null == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
