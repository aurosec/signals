// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signals_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SignalsFilterNotifier)
final signalsFilterProvider = SignalsFilterNotifierProvider._();

final class SignalsFilterNotifierProvider
    extends $NotifierProvider<SignalsFilterNotifier, WatchSignalsParams> {
  SignalsFilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signalsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signalsFilterNotifierHash();

  @$internal
  @override
  SignalsFilterNotifier create() => SignalsFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchSignalsParams value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchSignalsParams>(value),
    );
  }
}

String _$signalsFilterNotifierHash() =>
    r'347fe073cf1bc4cbb3d7d430ffa2318b8944e033';

abstract class _$SignalsFilterNotifier extends $Notifier<WatchSignalsParams> {
  WatchSignalsParams build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<WatchSignalsParams, WatchSignalsParams>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WatchSignalsParams, WatchSignalsParams>,
              WatchSignalsParams,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(signalsStream)
final signalsStreamProvider = SignalsStreamProvider._();

final class SignalsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<Either<SignalsFailure, List<SignalEntity>>>,
          Either<SignalsFailure, List<SignalEntity>>,
          Stream<Either<SignalsFailure, List<SignalEntity>>>
        >
    with
        $FutureModifier<Either<SignalsFailure, List<SignalEntity>>>,
        $StreamProvider<Either<SignalsFailure, List<SignalEntity>>> {
  SignalsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signalsStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signalsStreamHash();

  @$internal
  @override
  $StreamProviderElement<Either<SignalsFailure, List<SignalEntity>>>
  $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<Either<SignalsFailure, List<SignalEntity>>> create(Ref ref) {
    return signalsStream(ref);
  }
}

String _$signalsStreamHash() => r'843a9e4423c41455669ff0e60c8c4ef94a7ec47c';

@ProviderFor(signalDetailStream)
final signalDetailStreamProvider = SignalDetailStreamFamily._();

final class SignalDetailStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<Either<SignalsFailure, SignalEntity>>,
          Either<SignalsFailure, SignalEntity>,
          Stream<Either<SignalsFailure, SignalEntity>>
        >
    with
        $FutureModifier<Either<SignalsFailure, SignalEntity>>,
        $StreamProvider<Either<SignalsFailure, SignalEntity>> {
  SignalDetailStreamProvider._({
    required SignalDetailStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signalDetailStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signalDetailStreamHash();

  @override
  String toString() {
    return r'signalDetailStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Either<SignalsFailure, SignalEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Either<SignalsFailure, SignalEntity>> create(Ref ref) {
    final argument = this.argument as String;
    return signalDetailStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignalDetailStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signalDetailStreamHash() =>
    r'34cdb6a97cd5b760160917986f29f8980b1ff621';

final class SignalDetailStreamFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<Either<SignalsFailure, SignalEntity>>,
          String
        > {
  SignalDetailStreamFamily._()
    : super(
        retry: null,
        name: r'signalDetailStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SignalDetailStreamProvider call(String signalId) =>
      SignalDetailStreamProvider._(argument: signalId, from: this);

  @override
  String toString() => r'signalDetailStreamProvider';
}

@ProviderFor(isUserVip)
final isUserVipProvider = IsUserVipProvider._();

final class IsUserVipProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  IsUserVipProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isUserVipProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isUserVipHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isUserVip(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isUserVipHash() => r'2607864c78c4e196a4b66b0a33b5043b74015890';

@ProviderFor(ActiveMarketTab)
final activeMarketTabProvider = ActiveMarketTabProvider._();

final class ActiveMarketTabProvider
    extends $NotifierProvider<ActiveMarketTab, SignalMarket?> {
  ActiveMarketTabProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeMarketTabProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeMarketTabHash();

  @$internal
  @override
  ActiveMarketTab create() => ActiveMarketTab();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignalMarket? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignalMarket?>(value),
    );
  }
}

String _$activeMarketTabHash() => r'df0f26f765d8c850c03f060c959c255c5859ab37';

abstract class _$ActiveMarketTab extends $Notifier<SignalMarket?> {
  SignalMarket? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<SignalMarket?, SignalMarket?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignalMarket?, SignalMarket?>,
              SignalMarket?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
