// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'economic_event_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EconomicEventEntity {

 String get id; String get title; String get country; String get currency; ImpactLevel get impact; EventCategory get category; DateTime get scheduledAt; String get source; bool get isReleased; DateTime get createdAt; DateTime get updatedAt; String? get forecast; String? get previous; String? get actual; String? get unit; String? get description;
/// Create a copy of EconomicEventEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EconomicEventEntityCopyWith<EconomicEventEntity> get copyWith => _$EconomicEventEntityCopyWithImpl<EconomicEventEntity>(this as EconomicEventEntity, _$identity);

  /// Serializes this EconomicEventEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EconomicEventEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.country, country) || other.country == country)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.impact, impact) || other.impact == impact)&&(identical(other.category, category) || other.category == category)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&(identical(other.source, source) || other.source == source)&&(identical(other.isReleased, isReleased) || other.isReleased == isReleased)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.forecast, forecast) || other.forecast == forecast)&&(identical(other.previous, previous) || other.previous == previous)&&(identical(other.actual, actual) || other.actual == actual)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,country,currency,impact,category,scheduledAt,source,isReleased,createdAt,updatedAt,forecast,previous,actual,unit,description);

@override
String toString() {
  return 'EconomicEventEntity(id: $id, title: $title, country: $country, currency: $currency, impact: $impact, category: $category, scheduledAt: $scheduledAt, source: $source, isReleased: $isReleased, createdAt: $createdAt, updatedAt: $updatedAt, forecast: $forecast, previous: $previous, actual: $actual, unit: $unit, description: $description)';
}


}

/// @nodoc
abstract mixin class $EconomicEventEntityCopyWith<$Res>  {
  factory $EconomicEventEntityCopyWith(EconomicEventEntity value, $Res Function(EconomicEventEntity) _then) = _$EconomicEventEntityCopyWithImpl;
@useResult
$Res call({
 String id, String title, String country, String currency, ImpactLevel impact, EventCategory category, DateTime scheduledAt, String source, bool isReleased, DateTime createdAt, DateTime updatedAt, String? forecast, String? previous, String? actual, String? unit, String? description
});




}
/// @nodoc
class _$EconomicEventEntityCopyWithImpl<$Res>
    implements $EconomicEventEntityCopyWith<$Res> {
  _$EconomicEventEntityCopyWithImpl(this._self, this._then);

  final EconomicEventEntity _self;
  final $Res Function(EconomicEventEntity) _then;

/// Create a copy of EconomicEventEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? country = null,Object? currency = null,Object? impact = null,Object? category = null,Object? scheduledAt = null,Object? source = null,Object? isReleased = null,Object? createdAt = null,Object? updatedAt = null,Object? forecast = freezed,Object? previous = freezed,Object? actual = freezed,Object? unit = freezed,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,impact: null == impact ? _self.impact : impact // ignore: cast_nullable_to_non_nullable
as ImpactLevel,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as EventCategory,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isReleased: null == isReleased ? _self.isReleased : isReleased // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,forecast: freezed == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as String?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as String?,actual: freezed == actual ? _self.actual : actual // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EconomicEventEntity].
extension EconomicEventEntityPatterns on EconomicEventEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EconomicEventEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EconomicEventEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EconomicEventEntity value)  $default,){
final _that = this;
switch (_that) {
case _EconomicEventEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EconomicEventEntity value)?  $default,){
final _that = this;
switch (_that) {
case _EconomicEventEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String country,  String currency,  ImpactLevel impact,  EventCategory category,  DateTime scheduledAt,  String source,  bool isReleased,  DateTime createdAt,  DateTime updatedAt,  String? forecast,  String? previous,  String? actual,  String? unit,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EconomicEventEntity() when $default != null:
return $default(_that.id,_that.title,_that.country,_that.currency,_that.impact,_that.category,_that.scheduledAt,_that.source,_that.isReleased,_that.createdAt,_that.updatedAt,_that.forecast,_that.previous,_that.actual,_that.unit,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String country,  String currency,  ImpactLevel impact,  EventCategory category,  DateTime scheduledAt,  String source,  bool isReleased,  DateTime createdAt,  DateTime updatedAt,  String? forecast,  String? previous,  String? actual,  String? unit,  String? description)  $default,) {final _that = this;
switch (_that) {
case _EconomicEventEntity():
return $default(_that.id,_that.title,_that.country,_that.currency,_that.impact,_that.category,_that.scheduledAt,_that.source,_that.isReleased,_that.createdAt,_that.updatedAt,_that.forecast,_that.previous,_that.actual,_that.unit,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String country,  String currency,  ImpactLevel impact,  EventCategory category,  DateTime scheduledAt,  String source,  bool isReleased,  DateTime createdAt,  DateTime updatedAt,  String? forecast,  String? previous,  String? actual,  String? unit,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _EconomicEventEntity() when $default != null:
return $default(_that.id,_that.title,_that.country,_that.currency,_that.impact,_that.category,_that.scheduledAt,_that.source,_that.isReleased,_that.createdAt,_that.updatedAt,_that.forecast,_that.previous,_that.actual,_that.unit,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EconomicEventEntity extends EconomicEventEntity {
  const _EconomicEventEntity({required this.id, required this.title, required this.country, required this.currency, required this.impact, required this.category, required this.scheduledAt, required this.source, required this.isReleased, required this.createdAt, required this.updatedAt, this.forecast, this.previous, this.actual, this.unit, this.description}): super._();
  factory _EconomicEventEntity.fromJson(Map<String, dynamic> json) => _$EconomicEventEntityFromJson(json);

@override final  String id;
@override final  String title;
@override final  String country;
@override final  String currency;
@override final  ImpactLevel impact;
@override final  EventCategory category;
@override final  DateTime scheduledAt;
@override final  String source;
@override final  bool isReleased;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? forecast;
@override final  String? previous;
@override final  String? actual;
@override final  String? unit;
@override final  String? description;

/// Create a copy of EconomicEventEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EconomicEventEntityCopyWith<_EconomicEventEntity> get copyWith => __$EconomicEventEntityCopyWithImpl<_EconomicEventEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EconomicEventEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EconomicEventEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.country, country) || other.country == country)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.impact, impact) || other.impact == impact)&&(identical(other.category, category) || other.category == category)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&(identical(other.source, source) || other.source == source)&&(identical(other.isReleased, isReleased) || other.isReleased == isReleased)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.forecast, forecast) || other.forecast == forecast)&&(identical(other.previous, previous) || other.previous == previous)&&(identical(other.actual, actual) || other.actual == actual)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,country,currency,impact,category,scheduledAt,source,isReleased,createdAt,updatedAt,forecast,previous,actual,unit,description);

@override
String toString() {
  return 'EconomicEventEntity(id: $id, title: $title, country: $country, currency: $currency, impact: $impact, category: $category, scheduledAt: $scheduledAt, source: $source, isReleased: $isReleased, createdAt: $createdAt, updatedAt: $updatedAt, forecast: $forecast, previous: $previous, actual: $actual, unit: $unit, description: $description)';
}


}

/// @nodoc
abstract mixin class _$EconomicEventEntityCopyWith<$Res> implements $EconomicEventEntityCopyWith<$Res> {
  factory _$EconomicEventEntityCopyWith(_EconomicEventEntity value, $Res Function(_EconomicEventEntity) _then) = __$EconomicEventEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String country, String currency, ImpactLevel impact, EventCategory category, DateTime scheduledAt, String source, bool isReleased, DateTime createdAt, DateTime updatedAt, String? forecast, String? previous, String? actual, String? unit, String? description
});




}
/// @nodoc
class __$EconomicEventEntityCopyWithImpl<$Res>
    implements _$EconomicEventEntityCopyWith<$Res> {
  __$EconomicEventEntityCopyWithImpl(this._self, this._then);

  final _EconomicEventEntity _self;
  final $Res Function(_EconomicEventEntity) _then;

/// Create a copy of EconomicEventEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? country = null,Object? currency = null,Object? impact = null,Object? category = null,Object? scheduledAt = null,Object? source = null,Object? isReleased = null,Object? createdAt = null,Object? updatedAt = null,Object? forecast = freezed,Object? previous = freezed,Object? actual = freezed,Object? unit = freezed,Object? description = freezed,}) {
  return _then(_EconomicEventEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,impact: null == impact ? _self.impact : impact // ignore: cast_nullable_to_non_nullable
as ImpactLevel,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as EventCategory,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isReleased: null == isReleased ? _self.isReleased : isReleased // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,forecast: freezed == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as String?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as String?,actual: freezed == actual ? _self.actual : actual // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
