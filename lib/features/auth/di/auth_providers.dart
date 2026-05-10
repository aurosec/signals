import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/datasources/auth_remote_datasource.dart';
import '../data/datasources/user_local_datasource.dart';
import '../data/datasources/user_remote_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/entities/user_entity.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/user_repository.dart';

part 'auth_providers.g.dart';

// ─── Datasources ──────────────────────────────────────────

@Riverpod(keepAlive: true)
AuthRemoteDatasource authRemoteDatasource(Ref ref) {
  return AuthRemoteDatasourceImpl();
}

@Riverpod(keepAlive: true)
UserRemoteDatasource userRemoteDatasource(Ref ref) {
  return UserRemoteDatasourceImpl();
}

@Riverpod(keepAlive: true)
UserLocalDatasource userLocalDatasource(Ref ref) {
  return UserLocalDatasourceImpl();
}

// ─── Repositories ──────────────────────────────────────────

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDatasourceProvider),
    ref.watch(userRemoteDatasourceProvider),
  );
}

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) {
  return UserRepositoryImpl(
    ref.watch(userRemoteDatasourceProvider),
    ref.watch(userLocalDatasourceProvider),
  );
}

// ─── Stream de auth state ────────────────────────────────

@Riverpod(keepAlive: true)
Stream<UserEntity?> authStateChanges(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges.handleError((error, stack) {
    if (kDebugMode) {
      debugPrint('🔥 [auth_providers] Error capturado en el Stream de AuthStateChanges:');
      debugPrint('   Error: $error');
      debugPrint('   Stack: $stack');
    }
    // Podríamos relanzar o devolver null para detener el bucle
    // throw error; 
  });
}

@riverpod
UserEntity? currentUser(Ref ref) {
  return ref.watch(authStateChangesProvider).value;
}

/// Proveedor del perfil completo del usuario (incluye VIP y datos de Firestore)
/// Este proveedor es reactivo al cambio de usuario pero maneja su propio estado de carga.
@riverpod
class UserProfile extends _$UserProfile {
  @override
  Future<UserEntity?> build() async {
    // 1. Escuchamos al usuario actual de Firebase
    final authUser = ref.watch(currentUserProvider);
    if (authUser == null) return null;

    // 2. Obtenemos el perfil completo (Caché -> Firestore)
    try {
      return await ref.read(userRepositoryProvider).getUserById(authUser.uid);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ [UserProfile] Error al cargar perfil completo: $e');
      }
      // Fallback: Si todo falla, devolvemos los datos básicos de Auth para no romper la UI
      return authUser;
    }
  }

  /// Permite forzar una recarga del perfil (ej: tras una compra VIP)
  Future<void> refresh() async {
    final authUser = ref.read(currentUserProvider);
    if (authUser == null) return;
    
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      ref.read(userRepositoryProvider).refreshProfile(authUser.uid)
    );
  }
}
