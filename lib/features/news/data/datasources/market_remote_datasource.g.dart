// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_remote_datasource.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(marketRemoteDatasource)
final marketRemoteDatasourceProvider = MarketRemoteDatasourceProvider._();

final class MarketRemoteDatasourceProvider
    extends
        $FunctionalProvider<
          MarketRemoteDatasource,
          MarketRemoteDatasource,
          MarketRemoteDatasource
        >
    with $Provider<MarketRemoteDatasource> {
  MarketRemoteDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketRemoteDatasourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketRemoteDatasourceHash();

  @$internal
  @override
  $ProviderElement<MarketRemoteDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MarketRemoteDatasource create(Ref ref) {
    return marketRemoteDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarketRemoteDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarketRemoteDatasource>(value),
    );
  }
}

String _$marketRemoteDatasourceHash() =>
    r'adbdb5989f312dba977dae9fbab7c48ef373df70';
