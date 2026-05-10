import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';
part 'user_entity.g.dart';

// ─── Enums del sistema ───────────────────────────────────

/// Nivel de suscripción del usuario.
/// El backend (Firestore) es la fuente de verdad — nunca lo calcules en Flutter.
enum UserSubscriptionTier { free, vip }

/// Rol del usuario en el sistema.
/// 'admin' da acceso al panel de administración.
enum UserRole { user, admin }

// ─── Entidad ─────────────────────────────────────────────

/// Representa a un usuario autenticado con todos sus permisos.
///
/// Esta es LA entidad central de la app. Otros features (signals, admin)
/// la leen para decidir qué mostrar.
///
/// IMPORTANTE: Esta clase es pura Dart. No sabe nada de Firebase.
/// El mapeo Firebase → UserEntity ocurre en [UserModel] (data layer).
@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    @Default(false) bool emailVerified,
    @Default(UserSubscriptionTier.free) UserSubscriptionTier subscriptionTier,
    @Default(UserRole.user) UserRole role,
    DateTime? createdAt,
    DateTime? subscriptionExpiresAt,
  }) = _UserEntity;

  // Constructor privado necesario para agregar métodos a Freezed
  const UserEntity._();

  // ─── Helpers computados ──────────────────────────────

  /// true si tiene VIP activo (no expirado).
  /// Este getter es la única fuente de verdad para el blur de señales.
  bool get isVip {
    if (subscriptionTier != UserSubscriptionTier.vip) return false;
    if (subscriptionExpiresAt == null) return true; // sin fecha = vitalicio
    return subscriptionExpiresAt!.isAfter(DateTime.now());
  }

  /// true si puede acceder al Admin Panel.
  bool get isAdmin => role == UserRole.admin;

  /// Nombre para mostrar: displayName si existe, sino la parte local del email.
  String get displayNameOrEmail =>
      displayName?.isNotEmpty == true ? displayName! : email.split('@').first;

  factory UserEntity.fromJson(Map<String, dynamic> json) =>
      _$UserEntityFromJson(json);
}
