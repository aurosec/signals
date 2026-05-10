// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signals_remote_datasource.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(signalsRemoteDataSource)
final signalsRemoteDataSourceProvider = SignalsRemoteDataSourceProvider._();

final class SignalsRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          SignalsRemoteDataSource,
          SignalsRemoteDataSource,
          SignalsRemoteDataSource
        >
    with $Provider<SignalsRemoteDataSource> {
  SignalsRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signalsRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signalsRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<SignalsRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SignalsRemoteDataSource create(Ref ref) {
    return signalsRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignalsRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignalsRemoteDataSource>(value),
    );
  }
}

String _$signalsRemoteDataSourceHash() =>
    r'5980c8919d764fbfa57ce135628a03fc5a38c2bc';
