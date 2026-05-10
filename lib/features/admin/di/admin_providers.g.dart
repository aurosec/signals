// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(signalAdminRepository)
final signalAdminRepositoryProvider = SignalAdminRepositoryProvider._();

final class SignalAdminRepositoryProvider
    extends
        $FunctionalProvider<
          SignalAdminRepository,
          SignalAdminRepository,
          SignalAdminRepository
        >
    with $Provider<SignalAdminRepository> {
  SignalAdminRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signalAdminRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signalAdminRepositoryHash();

  @$internal
  @override
  $ProviderElement<SignalAdminRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SignalAdminRepository create(Ref ref) {
    return signalAdminRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignalAdminRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignalAdminRepository>(value),
    );
  }
}

String _$signalAdminRepositoryHash() =>
    r'6b2fc49acf80c95446ca9a219713d79ab89fe2c1';

@ProviderFor(userAdminRepository)
final userAdminRepositoryProvider = UserAdminRepositoryProvider._();

final class UserAdminRepositoryProvider
    extends
        $FunctionalProvider<
          UserAdminRepository,
          UserAdminRepository,
          UserAdminRepository
        >
    with $Provider<UserAdminRepository> {
  UserAdminRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userAdminRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userAdminRepositoryHash();

  @$internal
  @override
  $ProviderElement<UserAdminRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UserAdminRepository create(Ref ref) {
    return userAdminRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserAdminRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserAdminRepository>(value),
    );
  }
}

String _$userAdminRepositoryHash() =>
    r'a39ca970bab6c5e2f87f6b000d8ab7868b22e042';
