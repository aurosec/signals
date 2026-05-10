import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../data/repositories/signal_admin_repository_impl.dart';
import '../domain/repositories/signal_admin_repository.dart';
import '../data/repositories/user_admin_repository_impl.dart';
import '../domain/repositories/user_admin_repository.dart';

part 'admin_providers.g.dart';

@Riverpod(keepAlive: true)
SignalAdminRepository signalAdminRepository(Ref ref) {
  final api = ref.watch(apiClientProvider);
  return SignalAdminRepositoryImpl(api);
}

@Riverpod(keepAlive: true)
UserAdminRepository userAdminRepository(Ref ref) {
  final api = ref.watch(apiClientProvider);
  return UserAdminRepositoryImpl(api);
}
