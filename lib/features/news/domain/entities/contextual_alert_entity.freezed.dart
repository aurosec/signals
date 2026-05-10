// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contextual_alert_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContextualAlertEntity {

 String get eventId; String get signalId; String get pair; String get direction; RiskLevel get riskLevel; String get headline; String get detail; String get recommendation; DateTime get generatedAt;
/// Create a copy of ContextualAlertEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContextualAlertEntityCopyWith<ContextualAlertEntity> get copyWith => _$ContextualAlertEntityCopyWithImpl<ContextualAlertEntity>(this as ContextualAlertEntity, _$identity);

  /// Serializes this ContextualAlertEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContextualAlertEntity&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.signalId, signalId) || other.signalId == signalId)&&(identical(other.pair, pair) || other.pair == pair)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.riskLevel, riskLevel) || other.riskLevel == riskLevel)&&(identical(other.headline, headline) || other.headline == headline)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,signalId,pair,direction,riskLevel,headline,detail,recommendation,generatedAt);

@override
String toString() {
  return 'ContextualAlertEntity(eventId: $eventId, signalId: $signalId, pair: $pair, direction: $direction, riskLevel: $riskLevel, headline: $headline, detail: $detail, recommendation: $recommendation, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class $ContextualAlertEntityCopyWith<$Res>  {
  factory $ContextualAlertEntityCopyWith(ContextualAlertEntity value, $Res Function(ContextualAlertEntity) _then) = _$ContextualAlertEntityCopyWithImpl;
@useResult
$Res call({
 String eventId, String signalId, String pair, String direction, RiskLevel riskLevel, String headline, String detail, String recommendation, DateTime generatedAt
});




}
/// @nodoc
class _$ContextualAlertEntityCopyWithImpl<$Res>
    implements $ContextualAlertEntityCopyWith<$Res> {
  _$ContextualAlertEntityCopyWithImpl(this._self, this._then);

  final ContextualAlertEntity _self;
  final $Res Function(ContextualAlertEntity) _then;

/// Create a copy of ContextualAlertEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? signalId = null,Object? pair = null,Object? direction = null,Object? riskLevel = null,Object? headline = null,Object? detail = null,Object? recommendation = null,Object? generatedAt = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,signalId: null == signalId ? _self.signalId : signalId // ignore: cast_nullable_to_non_nullable
as String,pair: null == pair ? _self.pair : pair // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,riskLevel: null == riskLevel ? _self.riskLevel : riskLevel // ignore: cast_nullable_to_non_nullable
as RiskLevel,headline: null == headline ? _self.headline : headline // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,recommendation: null == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ContextualAlertEntity].
extension ContextualAlertEntityPatterns on ContextualAlertEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContextualAlertEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContextualAlertEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContextualAlertEntity value)  $default,){
final _that = this;
switch (_that) {
case _ContextualAlertEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContextualAlertEntity value)?  $default,){
final _that = this;
switch (_that) {
case _ContextualAlertEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String signalId,  String pair,  String direction,  RiskLevel riskLevel,  String headline,  String detail,  String recommendation,  DateTime generatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContextualAlertEntity() when $default != null:
return $default(_that.eventId,_that.signalId,_that.pair,_that.direction,_that.riskLevel,_that.headline,_that.detail,_that.recommendation,_that.generatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String signalId,  String pair,  String direction,  RiskLevel riskLevel,  String headline,  String detail,  String recommendation,  DateTime generatedAt)  $default,) {final _that = this;
switch (_that) {
case _ContextualAlertEntity():
return $default(_that.eventId,_that.signalId,_that.pair,_that.direction,_that.riskLevel,_that.headline,_that.detail,_that.recommendation,_that.generatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String signalId,  String pair,  String direction,  RiskLevel riskLevel,  String headline,  String detail,  String recommendation,  DateTime generatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ContextualAlertEntity() when $default != null:
return $default(_that.eventId,_that.signalId,_that.pair,_that.direction,_that.riskLevel,_that.headline,_that.detail,_that.recommendation,_that.generatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContextualAlertEntity extends ContextualAlertEntity {
  const _ContextualAlertEntity({required this.eventId, required this.signalId, required this.pair, required this.direction, required this.riskLevel, required this.headline, required this.detail, required this.recommendation, required this.generatedAt}): super._();
  factory _ContextualAlertEntity.fromJson(Map<String, dynamic> json) => _$ContextualAlertEntityFromJson(json);

@override final  String eventId;
@override final  String signalId;
@override final  String pair;
@override final  String direction;
@override final  RiskLevel riskLevel;
@override final  String headline;
@override final  String detail;
@override final  String recommendation;
@override final  DateTime generatedAt;

/// Create a copy of ContextualAlertEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContextualAlertEntityCopyWith<_ContextualAlertEntity> get copyWith => __$ContextualAlertEntityCopyWithImpl<_ContextualAlertEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContextualAlertEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContextualAlertEntity&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.signalId, signalId) || other.signalId == signalId)&&(identical(other.pair, pair) || other.pair == pair)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.riskLevel, riskLevel) || other.riskLevel == riskLevel)&&(identical(other.headline, headline) || other.headline == headline)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,signalId,pair,direction,riskLevel,headline,detail,recommendation,generatedAt);

@override
String toString() {
  return 'ContextualAlertEntity(eventId: $eventId, signalId: $signalId, pair: $pair, direction: $direction, riskLevel: $riskLevel, headline: $headline, detail: $detail, recommendation: $recommendation, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class _$ContextualAlertEntityCopyWith<$Res> implements $ContextualAlertEntityCopyWith<$Res> {
  factory _$ContextualAlertEntityCopyWith(_ContextualAlertEntity value, $Res Function(_ContextualAlertEntity) _then) = __$ContextualAlertEntityCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String signalId, String pair, String direction, RiskLevel riskLevel, String headline, String detail, String recommendation, DateTime generatedAt
});




}
/// @nodoc
class __$ContextualAlertEntityCopyWithImpl<$Res>
    implements _$ContextualAlertEntityCopyWith<$Res> {
  __$ContextualAlertEntityCopyWithImpl(this._self, this._then);

  final _ContextualAlertEntity _self;
  final $Res Function(_ContextualAlertEntity) _then;

/// Create a copy of ContextualAlertEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? signalId = null,Object? pair = null,Object? direction = null,Object? riskLevel = null,Object? headline = null,Object? detail = null,Object? recommendation = null,Object? generatedAt = null,}) {
  return _then(_ContextualAlertEntity(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,signalId: null == signalId ? _self.signalId : signalId // ignore: cast_nullable_to_non_nullable
as String,pair: null == pair ? _self.pair : pair // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,riskLevel: null == riskLevel ? _self.riskLevel : riskLevel // ignore: cast_nullable_to_non_nullable
as RiskLevel,headline: null == headline ? _self.headline : headline // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,recommendation: null == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
