// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_preferences_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationPreferences {

 bool get crypto; bool get forex; bool get stocks; bool get commodities; bool get tpAlerts; bool get newSignals; bool get economicEvents; bool get highImpactOnly;
/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferencesCopyWith<NotificationPreferences> get copyWith => _$NotificationPreferencesCopyWithImpl<NotificationPreferences>(this as NotificationPreferences, _$identity);

  /// Serializes this NotificationPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferences&&(identical(other.crypto, crypto) || other.crypto == crypto)&&(identical(other.forex, forex) || other.forex == forex)&&(identical(other.stocks, stocks) || other.stocks == stocks)&&(identical(other.commodities, commodities) || other.commodities == commodities)&&(identical(other.tpAlerts, tpAlerts) || other.tpAlerts == tpAlerts)&&(identical(other.newSignals, newSignals) || other.newSignals == newSignals)&&(identical(other.economicEvents, economicEvents) || other.economicEvents == economicEvents)&&(identical(other.highImpactOnly, highImpactOnly) || other.highImpactOnly == highImpactOnly));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,crypto,forex,stocks,commodities,tpAlerts,newSignals,economicEvents,highImpactOnly);

@override
String toString() {
  return 'NotificationPreferences(crypto: $crypto, forex: $forex, stocks: $stocks, commodities: $commodities, tpAlerts: $tpAlerts, newSignals: $newSignals, economicEvents: $economicEvents, highImpactOnly: $highImpactOnly)';
}


}

/// @nodoc
abstract mixin class $NotificationPreferencesCopyWith<$Res>  {
  factory $NotificationPreferencesCopyWith(NotificationPreferences value, $Res Function(NotificationPreferences) _then) = _$NotificationPreferencesCopyWithImpl;
@useResult
$Res call({
 bool crypto, bool forex, bool stocks, bool commodities, bool tpAlerts, bool newSignals, bool economicEvents, bool highImpactOnly
});




}
/// @nodoc
class _$NotificationPreferencesCopyWithImpl<$Res>
    implements $NotificationPreferencesCopyWith<$Res> {
  _$NotificationPreferencesCopyWithImpl(this._self, this._then);

  final NotificationPreferences _self;
  final $Res Function(NotificationPreferences) _then;

/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crypto = null,Object? forex = null,Object? stocks = null,Object? commodities = null,Object? tpAlerts = null,Object? newSignals = null,Object? economicEvents = null,Object? highImpactOnly = null,}) {
  return _then(_self.copyWith(
crypto: null == crypto ? _self.crypto : crypto // ignore: cast_nullable_to_non_nullable
as bool,forex: null == forex ? _self.forex : forex // ignore: cast_nullable_to_non_nullable
as bool,stocks: null == stocks ? _self.stocks : stocks // ignore: cast_nullable_to_non_nullable
as bool,commodities: null == commodities ? _self.commodities : commodities // ignore: cast_nullable_to_non_nullable
as bool,tpAlerts: null == tpAlerts ? _self.tpAlerts : tpAlerts // ignore: cast_nullable_to_non_nullable
as bool,newSignals: null == newSignals ? _self.newSignals : newSignals // ignore: cast_nullable_to_non_nullable
as bool,economicEvents: null == economicEvents ? _self.economicEvents : economicEvents // ignore: cast_nullable_to_non_nullable
as bool,highImpactOnly: null == highImpactOnly ? _self.highImpactOnly : highImpactOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPreferences].
extension NotificationPreferencesPatterns on NotificationPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPreferences value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool crypto,  bool forex,  bool stocks,  bool commodities,  bool tpAlerts,  bool newSignals,  bool economicEvents,  bool highImpactOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
return $default(_that.crypto,_that.forex,_that.stocks,_that.commodities,_that.tpAlerts,_that.newSignals,_that.economicEvents,_that.highImpactOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool crypto,  bool forex,  bool stocks,  bool commodities,  bool tpAlerts,  bool newSignals,  bool economicEvents,  bool highImpactOnly)  $default,) {final _that = this;
switch (_that) {
case _NotificationPreferences():
return $default(_that.crypto,_that.forex,_that.stocks,_that.commodities,_that.tpAlerts,_that.newSignals,_that.economicEvents,_that.highImpactOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool crypto,  bool forex,  bool stocks,  bool commodities,  bool tpAlerts,  bool newSignals,  bool economicEvents,  bool highImpactOnly)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
return $default(_that.crypto,_that.forex,_that.stocks,_that.commodities,_that.tpAlerts,_that.newSignals,_that.economicEvents,_that.highImpactOnly);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationPreferences implements NotificationPreferences {
  const _NotificationPreferences({this.crypto = true, this.forex = true, this.stocks = false, this.commodities = false, this.tpAlerts = true, this.newSignals = true, this.economicEvents = false, this.highImpactOnly = false});
  factory _NotificationPreferences.fromJson(Map<String, dynamic> json) => _$NotificationPreferencesFromJson(json);

@override@JsonKey() final  bool crypto;
@override@JsonKey() final  bool forex;
@override@JsonKey() final  bool stocks;
@override@JsonKey() final  bool commodities;
@override@JsonKey() final  bool tpAlerts;
@override@JsonKey() final  bool newSignals;
@override@JsonKey() final  bool economicEvents;
@override@JsonKey() final  bool highImpactOnly;

/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPreferencesCopyWith<_NotificationPreferences> get copyWith => __$NotificationPreferencesCopyWithImpl<_NotificationPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPreferences&&(identical(other.crypto, crypto) || other.crypto == crypto)&&(identical(other.forex, forex) || other.forex == forex)&&(identical(other.stocks, stocks) || other.stocks == stocks)&&(identical(other.commodities, commodities) || other.commodities == commodities)&&(identical(other.tpAlerts, tpAlerts) || other.tpAlerts == tpAlerts)&&(identical(other.newSignals, newSignals) || other.newSignals == newSignals)&&(identical(other.economicEvents, economicEvents) || other.economicEvents == economicEvents)&&(identical(other.highImpactOnly, highImpactOnly) || other.highImpactOnly == highImpactOnly));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,crypto,forex,stocks,commodities,tpAlerts,newSignals,economicEvents,highImpactOnly);

@override
String toString() {
  return 'NotificationPreferences(crypto: $crypto, forex: $forex, stocks: $stocks, commodities: $commodities, tpAlerts: $tpAlerts, newSignals: $newSignals, economicEvents: $economicEvents, highImpactOnly: $highImpactOnly)';
}


}

/// @nodoc
abstract mixin class _$NotificationPreferencesCopyWith<$Res> implements $NotificationPreferencesCopyWith<$Res> {
  factory _$NotificationPreferencesCopyWith(_NotificationPreferences value, $Res Function(_NotificationPreferences) _then) = __$NotificationPreferencesCopyWithImpl;
@override @useResult
$Res call({
 bool crypto, bool forex, bool stocks, bool commodities, bool tpAlerts, bool newSignals, bool economicEvents, bool highImpactOnly
});




}
/// @nodoc
class __$NotificationPreferencesCopyWithImpl<$Res>
    implements _$NotificationPreferencesCopyWith<$Res> {
  __$NotificationPreferencesCopyWithImpl(this._self, this._then);

  final _NotificationPreferences _self;
  final $Res Function(_NotificationPreferences) _then;

/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crypto = null,Object? forex = null,Object? stocks = null,Object? commodities = null,Object? tpAlerts = null,Object? newSignals = null,Object? economicEvents = null,Object? highImpactOnly = null,}) {
  return _then(_NotificationPreferences(
crypto: null == crypto ? _self.crypto : crypto // ignore: cast_nullable_to_non_nullable
as bool,forex: null == forex ? _self.forex : forex // ignore: cast_nullable_to_non_nullable
as bool,stocks: null == stocks ? _self.stocks : stocks // ignore: cast_nullable_to_non_nullable
as bool,commodities: null == commodities ? _self.commodities : commodities // ignore: cast_nullable_to_non_nullable
as bool,tpAlerts: null == tpAlerts ? _self.tpAlerts : tpAlerts // ignore: cast_nullable_to_non_nullable
as bool,newSignals: null == newSignals ? _self.newSignals : newSignals // ignore: cast_nullable_to_non_nullable
as bool,economicEvents: null == economicEvents ? _self.economicEvents : economicEvents // ignore: cast_nullable_to_non_nullable
as bool,highImpactOnly: null == highImpactOnly ? _self.highImpactOnly : highImpactOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
