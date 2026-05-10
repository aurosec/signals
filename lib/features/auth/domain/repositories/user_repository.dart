import '../entities/user_entity.dart';

/// Contrato para la gestión de perfiles de usuario, roles y suscripciones VIP.
abstract interface class UserRepository {
  /// Obtiene los datos completos del perfil desde Firestore.
  Future<UserEntity> getUserById(String uid);

  /// Recarga el perfil (útil tras compras o cambios de admin).
  Future<UserEntity> refreshProfile(String uid);

  Future<void> updateDisplayName(String uid, String name);

  Future<void> updateFcmToken(String uid, String token);
}
