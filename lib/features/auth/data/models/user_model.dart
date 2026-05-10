import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../domain/entities/user_entity.dart';

/// Modelo de datos — vive en la capa data.
/// Traduce entre formatos externos (Firebase Auth, Firestore) y nuestra entidad de dominio.
class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final bool emailVerified;
  final String subscriptionTier; // guardado como string en Firestore
  final String role;             // guardado como string en Firestore
  final DateTime? createdAt;
  final DateTime? subscriptionExpiresAt;

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    this.emailVerified = false,
    this.subscriptionTier = 'free',
    this.role = 'user',
    this.createdAt,
    this.subscriptionExpiresAt,
  });

  // ─── Firebase Auth → Model ────────────────────────────
  factory UserModel.fromFirebaseUser(fb.User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoURL: user.photoURL,
      emailVerified: user.emailVerified,
      createdAt: user.metadata.creationTime,
    );
  }

  // ─── Firestore → Model ────────────────────────────────
  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return UserModel(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String?,
      photoURL: data['photoURL'] as String?,
      emailVerified: data['emailVerified'] as bool? ?? false,
      subscriptionTier: data['subscriptionTier'] as String? ?? 'free',
      role: data['role'] as String? ?? 'user',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      subscriptionExpiresAt:
          (data['subscriptionExpiresAt'] as Timestamp?)?.toDate(),
    );
  }

  // ─── Model → Firestore ────────────────────────────────
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      if (displayName != null) 'displayName': displayName,
      if (photoURL != null) 'photoURL': photoURL,
      'emailVerified': emailVerified,
      'subscriptionTier': subscriptionTier,
      'role': role,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (subscriptionExpiresAt != null)
        'subscriptionExpiresAt': Timestamp.fromDate(subscriptionExpiresAt!),
    };
  }

  // ─── Model → Entity ───────────────────────────────────
  UserEntity toEntity() {
    return UserEntity(
      uid: uid,
      email: email,
      displayName: displayName,
      photoURL: photoURL,
      emailVerified: emailVerified,
      subscriptionTier: _parseTier(subscriptionTier),
      role: _parseRole(role),
      createdAt: createdAt,
      subscriptionExpiresAt: subscriptionExpiresAt,
    );
  }

  UserSubscriptionTier _parseTier(String value) {
    return switch (value) {
      'vip' => UserSubscriptionTier.vip,
      _     => UserSubscriptionTier.free,
    };
  }

  UserRole _parseRole(String value) {
    return switch (value) {
      'admin' => UserRole.admin,
      _       => UserRole.user,
    };
  }
}
