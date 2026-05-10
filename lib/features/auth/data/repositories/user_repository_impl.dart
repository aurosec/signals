import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_local_datasource.dart';
import '../datasources/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDatasource _remote;
  final UserLocalDatasource _local;

  const UserRepositoryImpl(this._remote, this._local);

  @override
  Future<UserEntity> getUserById(String uid) async {
    // 1. Intentar caché local primero (Offline-first)
    final cached = await _local.getUser(uid);
    if (cached != null) return cached;

    // 2. Si no hay caché, ir a remoto
    final model = await _remote.getUserProfile(uid);
    if (model == null) throw Exception('Usuario no encontrado');
    
    final entity = model.toEntity();
    await _local.saveUser(entity); // Guardar en caché para la próxima
    return entity;
  }

  @override
  Future<UserEntity> refreshProfile(String uid) async {
    // Forzamos actualización desde remoto
    final model = await _remote.getUserProfile(uid);
    if (model == null) throw Exception('Usuario no encontrado');
    
    final entity = model.toEntity();
    await _local.saveUser(entity);
    return entity;
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    await _remote.updateDisplayName(uid, name);
    // Actualizar caché local tras el cambio exitoso
    final cached = await _local.getUser(uid);
    if (cached != null) {
      await _local.saveUser(cached.copyWith(displayName: name));
    }
  }

  @override
  Future<void> updateFcmToken(String uid, String token) => 
      _remote.updateFcmToken(uid, token);
}
