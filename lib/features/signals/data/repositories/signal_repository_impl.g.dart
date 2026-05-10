// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signal_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(signalsRepository)
final signalsRepositoryProvider = SignalsRepositoryProvider._();

final class SignalsRepositoryProvider
    extends
        $FunctionalProvider<
          SignalsRepository,
          SignalsRepository,
          SignalsRepository
        >
    with $Provider<SignalsRepository> {
  SignalsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signalsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signalsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SignalsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SignalsRepository create(Ref ref) {
    return signalsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignalsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignalsRepository>(value),
    );
  }
}

String _$signalsRepositoryHash() => r'91bed3b09738fc16c47e3177032fc31d8356ad3c';
