// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_api_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminApiService)
final adminApiServiceProvider = AdminApiServiceProvider._();

final class AdminApiServiceProvider
    extends
        $FunctionalProvider<AdminApiService, AdminApiService, AdminApiService>
    with $Provider<AdminApiService> {
  AdminApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminApiServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminApiServiceHash();

  @$internal
  @override
  $ProviderElement<AdminApiService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AdminApiService create(Ref ref) {
    return adminApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminApiService>(value),
    );
  }
}

String _$adminApiServiceHash() => r'4b05e9df808326465daa28b5dc2c0c4e4007c0ed';
