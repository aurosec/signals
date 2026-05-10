// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationPreferences _$NotificationPreferencesFromJson(
  Map<String, dynamic> json,
) => _NotificationPreferences(
  crypto: json['crypto'] as bool? ?? true,
  forex: json['forex'] as bool? ?? true,
  stocks: json['stocks'] as bool? ?? false,
  commodities: json['commodities'] as bool? ?? false,
  tpAlerts: json['tpAlerts'] as bool? ?? true,
  newSignals: json['newSignals'] as bool? ?? true,
  economicEvents: json['economicEvents'] as bool? ?? false,
  highImpactOnly: json['highImpactOnly'] as bool? ?? false,
);

Map<String, dynamic> _$NotificationPreferencesToJson(
  _NotificationPreferences instance,
) => <String, dynamic>{
  'crypto': instance.crypto,
  'forex': instance.forex,
  'stocks': instance.stocks,
  'commodities': instance.commodities,
  'tpAlerts': instance.tpAlerts,
  'newSignals': instance.newSignals,
  'economicEvents': instance.economicEvents,
  'highImpactOnly': instance.highImpactOnly,
};

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NotificationPreferencesNotifier)
final notificationPreferencesProvider =
    NotificationPreferencesNotifierProvider._();

final class NotificationPreferencesNotifierProvider
    extends
        $NotifierProvider<
          NotificationPreferencesNotifier,
          NotificationPreferences
        > {
  NotificationPreferencesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPreferencesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPreferencesNotifierHash();

  @$internal
  @override
  NotificationPreferencesNotifier create() => NotificationPreferencesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPreferences>(value),
    );
  }
}

String _$notificationPreferencesNotifierHash() =>
    r'982c922f6f18a84f389462d7e5fd79fc3a97dac0';

abstract class _$NotificationPreferencesNotifier
    extends $Notifier<NotificationPreferences> {
  NotificationPreferences build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<NotificationPreferences, NotificationPreferences>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotificationPreferences, NotificationPreferences>,
              NotificationPreferences,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
