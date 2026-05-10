// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dashboardStats)
final dashboardStatsProvider = DashboardStatsProvider._();

final class DashboardStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<DashboardStats>,
          DashboardStats,
          FutureOr<DashboardStats>
        >
    with $FutureModifier<DashboardStats>, $FutureProvider<DashboardStats> {
  DashboardStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardStatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardStatsHash();

  @$internal
  @override
  $FutureProviderElement<DashboardStats> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardStats> create(Ref ref) {
    return dashboardStats(ref);
  }
}

String _$dashboardStatsHash() => r'38fd66d233beedfc6072dd6334336cc211885bbf';

@ProviderFor(AdminSignalsFilterNotifier)
final adminSignalsFilterProvider = AdminSignalsFilterNotifierProvider._();

final class AdminSignalsFilterNotifierProvider
    extends $NotifierProvider<AdminSignalsFilterNotifier, AdminSignalsFilter> {
  AdminSignalsFilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSignalsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSignalsFilterNotifierHash();

  @$internal
  @override
  AdminSignalsFilterNotifier create() => AdminSignalsFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminSignalsFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminSignalsFilter>(value),
    );
  }
}

String _$adminSignalsFilterNotifierHash() =>
    r'b95013933ae07e8e01d308a07848ba28c167db93';

abstract class _$AdminSignalsFilterNotifier
    extends $Notifier<AdminSignalsFilter> {
  AdminSignalsFilter build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AdminSignalsFilter, AdminSignalsFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AdminSignalsFilter, AdminSignalsFilter>,
              AdminSignalsFilter,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(adminSignalsList)
final adminSignalsListProvider = AdminSignalsListProvider._();

final class AdminSignalsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdminSignalsList>,
          AdminSignalsList,
          FutureOr<AdminSignalsList>
        >
    with $FutureModifier<AdminSignalsList>, $FutureProvider<AdminSignalsList> {
  AdminSignalsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSignalsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSignalsListHash();

  @$internal
  @override
  $FutureProviderElement<AdminSignalsList> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AdminSignalsList> create(Ref ref) {
    return adminSignalsList(ref);
  }
}

String _$adminSignalsListHash() => r'2103f25eff97b0356b9bcf3855bca7dea2ce58dc';

@ProviderFor(signalEventHistory)
final signalEventHistoryProvider = SignalEventHistoryFamily._();

final class SignalEventHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminSignalEvent>>,
          List<AdminSignalEvent>,
          FutureOr<List<AdminSignalEvent>>
        >
    with
        $FutureModifier<List<AdminSignalEvent>>,
        $FutureProvider<List<AdminSignalEvent>> {
  SignalEventHistoryProvider._({
    required SignalEventHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signalEventHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signalEventHistoryHash();

  @override
  String toString() {
    return r'signalEventHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<AdminSignalEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminSignalEvent>> create(Ref ref) {
    final argument = this.argument as String;
    return signalEventHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignalEventHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signalEventHistoryHash() =>
    r'2d426a35fa95966cf6546194bb5bd523105ec431';

final class SignalEventHistoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<AdminSignalEvent>>, String> {
  SignalEventHistoryFamily._()
    : super(
        retry: null,
        name: r'signalEventHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SignalEventHistoryProvider call(String signalId) =>
      SignalEventHistoryProvider._(argument: signalId, from: this);

  @override
  String toString() => r'signalEventHistoryProvider';
}

@ProviderFor(AdminSignalFormNotifier)
final adminSignalFormProvider = AdminSignalFormNotifierProvider._();

final class AdminSignalFormNotifierProvider
    extends $NotifierProvider<AdminSignalFormNotifier, AdminSignalForm> {
  AdminSignalFormNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSignalFormProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSignalFormNotifierHash();

  @$internal
  @override
  AdminSignalFormNotifier create() => AdminSignalFormNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminSignalForm value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminSignalForm>(value),
    );
  }
}

String _$adminSignalFormNotifierHash() =>
    r'46f6bd366227568044623aecd51825644d56fb09';

abstract class _$AdminSignalFormNotifier extends $Notifier<AdminSignalForm> {
  AdminSignalForm build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AdminSignalForm, AdminSignalForm>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AdminSignalForm, AdminSignalForm>,
              AdminSignalForm,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(AdminCreateSignalNotifier)
final adminCreateSignalProvider = AdminCreateSignalNotifierProvider._();

final class AdminCreateSignalNotifierProvider
    extends $NotifierProvider<AdminCreateSignalNotifier, AsyncValue<String?>> {
  AdminCreateSignalNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminCreateSignalProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminCreateSignalNotifierHash();

  @$internal
  @override
  AdminCreateSignalNotifier create() => AdminCreateSignalNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<String?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<String?>>(value),
    );
  }
}

String _$adminCreateSignalNotifierHash() =>
    r'c9102d9d360c2db0d447469982acc1cff6c45b48';

abstract class _$AdminCreateSignalNotifier
    extends $Notifier<AsyncValue<String?>> {
  AsyncValue<String?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, AsyncValue<String?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String?>, AsyncValue<String?>>,
              AsyncValue<String?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Estado compartido para todas las operaciones de edición.
/// Se resetea automáticamente después de cada operación.

@ProviderFor(AdminSignalOperationNotifier)
final adminSignalOperationProvider = AdminSignalOperationNotifierProvider._();

/// Estado compartido para todas las operaciones de edición.
/// Se resetea automáticamente después de cada operación.
final class AdminSignalOperationNotifierProvider
    extends $NotifierProvider<AdminSignalOperationNotifier, AsyncValue<Unit?>> {
  /// Estado compartido para todas las operaciones de edición.
  /// Se resetea automáticamente después de cada operación.
  AdminSignalOperationNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSignalOperationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSignalOperationNotifierHash();

  @$internal
  @override
  AdminSignalOperationNotifier create() => AdminSignalOperationNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Unit?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Unit?>>(value),
    );
  }
}

String _$adminSignalOperationNotifierHash() =>
    r'20361449a1cee326127168878dd58af7ba73f6c7';

/// Estado compartido para todas las operaciones de edición.
/// Se resetea automáticamente después de cada operación.

abstract class _$AdminSignalOperationNotifier
    extends $Notifier<AsyncValue<Unit?>> {
  AsyncValue<Unit?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Unit?>, AsyncValue<Unit?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Unit?>, AsyncValue<Unit?>>,
              AsyncValue<Unit?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(adminUsers)
final adminUsersProvider = AdminUsersFamily._();

final class AdminUsersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminUserSummary>>,
          List<AdminUserSummary>,
          FutureOr<List<AdminUserSummary>>
        >
    with
        $FutureModifier<List<AdminUserSummary>>,
        $FutureProvider<List<AdminUserSummary>> {
  AdminUsersProvider._({
    required AdminUsersFamily super.from,
    required ({String? tier, String? search, int limit}) super.argument,
  }) : super(
         retry: null,
         name: r'adminUsersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminUsersHash();

  @override
  String toString() {
    return r'adminUsersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<AdminUserSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminUserSummary>> create(Ref ref) {
    final argument =
        this.argument as ({String? tier, String? search, int limit});
    return adminUsers(
      ref,
      tier: argument.tier,
      search: argument.search,
      limit: argument.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AdminUsersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminUsersHash() => r'8d1a0c4d44e4c5299be19794d916a6dc8f5c0761';

final class AdminUsersFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<AdminUserSummary>>,
          ({String? tier, String? search, int limit})
        > {
  AdminUsersFamily._()
    : super(
        retry: null,
        name: r'adminUsersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdminUsersProvider call({String? tier, String? search, int limit = 50}) =>
      AdminUsersProvider._(
        argument: (tier: tier, search: search, limit: limit),
        from: this,
      );

  @override
  String toString() => r'adminUsersProvider';
}

@ProviderFor(AdminUpdateUserTierNotifier)
final adminUpdateUserTierProvider = AdminUpdateUserTierNotifierProvider._();

final class AdminUpdateUserTierNotifierProvider
    extends $NotifierProvider<AdminUpdateUserTierNotifier, AsyncValue<Unit?>> {
  AdminUpdateUserTierNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminUpdateUserTierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminUpdateUserTierNotifierHash();

  @$internal
  @override
  AdminUpdateUserTierNotifier create() => AdminUpdateUserTierNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Unit?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Unit?>>(value),
    );
  }
}

String _$adminUpdateUserTierNotifierHash() =>
    r'aa22569ba756bf6968bb272b02226f7d76bc0870';

abstract class _$AdminUpdateUserTierNotifier
    extends $Notifier<AsyncValue<Unit?>> {
  AsyncValue<Unit?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Unit?>, AsyncValue<Unit?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Unit?>, AsyncValue<Unit?>>,
              AsyncValue<Unit?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
