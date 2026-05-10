// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider para los eventos de hoy

@ProviderFor(todayEvents)
final todayEventsProvider = TodayEventsProvider._();

/// Provider para los eventos de hoy

final class TodayEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EconomicEventEntity>>,
          List<EconomicEventEntity>,
          FutureOr<List<EconomicEventEntity>>
        >
    with
        $FutureModifier<List<EconomicEventEntity>>,
        $FutureProvider<List<EconomicEventEntity>> {
  /// Provider para los eventos de hoy
  TodayEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<EconomicEventEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<EconomicEventEntity>> create(Ref ref) {
    return todayEvents(ref);
  }
}

String _$todayEventsHash() => r'd69eddd27c7aba0933104f7fd93408e6f3a3260e';

/// Provider para los eventos de la semana

@ProviderFor(weekEvents)
final weekEventsProvider = WeekEventsProvider._();

/// Provider para los eventos de la semana

final class WeekEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EconomicEventEntity>>,
          List<EconomicEventEntity>,
          FutureOr<List<EconomicEventEntity>>
        >
    with
        $FutureModifier<List<EconomicEventEntity>>,
        $FutureProvider<List<EconomicEventEntity>> {
  /// Provider para los eventos de la semana
  WeekEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weekEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weekEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<EconomicEventEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<EconomicEventEntity>> create(Ref ref) {
    return weekEvents(ref);
  }
}

String _$weekEventsHash() => r'0f11d77d76fa8e7a28ff15199f4e6e8ef734cc3d';

/// Provider para las alertas contextuales (ContextEngine)

@ProviderFor(contextAlerts)
final contextAlertsProvider = ContextAlertsFamily._();

/// Provider para las alertas contextuales (ContextEngine)

final class ContextAlertsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ContextualAlertEntity>>,
          List<ContextualAlertEntity>,
          FutureOr<List<ContextualAlertEntity>>
        >
    with
        $FutureModifier<List<ContextualAlertEntity>>,
        $FutureProvider<List<ContextualAlertEntity>> {
  /// Provider para las alertas contextuales (ContextEngine)
  ContextAlertsProvider._({
    required ContextAlertsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'contextAlertsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$contextAlertsHash();

  @override
  String toString() {
    return r'contextAlertsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ContextualAlertEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ContextualAlertEntity>> create(Ref ref) {
    final argument = this.argument as int;
    return contextAlerts(ref, minutes: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ContextAlertsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$contextAlertsHash() => r'e1f1919796021b5ea9761a76cd671131643980a6';

/// Provider para las alertas contextuales (ContextEngine)

final class ContextAlertsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ContextualAlertEntity>>, int> {
  ContextAlertsFamily._()
    : super(
        retry: null,
        name: r'contextAlertsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provider para las alertas contextuales (ContextEngine)

  ContextAlertsProvider call({int minutes = 60}) =>
      ContextAlertsProvider._(argument: minutes, from: this);

  @override
  String toString() => r'contextAlertsProvider';
}

/// Filtro de impacto para la UI del calendario

@ProviderFor(CalendarImpactFilter)
final calendarImpactFilterProvider = CalendarImpactFilterProvider._();

/// Filtro de impacto para la UI del calendario
final class CalendarImpactFilterProvider
    extends $NotifierProvider<CalendarImpactFilter, ImpactLevel?> {
  /// Filtro de impacto para la UI del calendario
  CalendarImpactFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarImpactFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarImpactFilterHash();

  @$internal
  @override
  CalendarImpactFilter create() => CalendarImpactFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImpactLevel? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImpactLevel?>(value),
    );
  }
}

String _$calendarImpactFilterHash() =>
    r'd79cbc17aa7074033155c82e7a0827484844aa8e';

/// Filtro de impacto para la UI del calendario

abstract class _$CalendarImpactFilter extends $Notifier<ImpactLevel?> {
  ImpactLevel? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ImpactLevel?, ImpactLevel?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ImpactLevel?, ImpactLevel?>,
              ImpactLevel?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
