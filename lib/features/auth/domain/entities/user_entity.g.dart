// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserEntity _$UserEntityFromJson(Map<String, dynamic> json) => _UserEntity(
  uid: json['uid'] as String,
  email: json['email'] as String,
  displayName: json['displayName'] as String?,
  photoURL: json['photoURL'] as String?,
  emailVerified: json['emailVerified'] as bool? ?? false,
  subscriptionTier:
      $enumDecodeNullable(
        _$UserSubscriptionTierEnumMap,
        json['subscriptionTier'],
      ) ??
      UserSubscriptionTier.free,
  role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ?? UserRole.user,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  subscriptionExpiresAt: json['subscriptionExpiresAt'] == null
      ? null
      : DateTime.parse(json['subscriptionExpiresAt'] as String),
);

Map<String, dynamic> _$UserEntityToJson(
  _UserEntity instance,
) => <String, dynamic>{
  'uid': instance.uid,
  'email': instance.email,
  'displayName': instance.displayName,
  'photoURL': instance.photoURL,
  'emailVerified': instance.emailVerified,
  'subscriptionTier': _$UserSubscriptionTierEnumMap[instance.subscriptionTier]!,
  'role': _$UserRoleEnumMap[instance.role]!,
  'createdAt': instance.createdAt?.toIso8601String(),
  'subscriptionExpiresAt': instance.subscriptionExpiresAt?.toIso8601String(),
};

const _$UserSubscriptionTierEnumMap = {
  UserSubscriptionTier.free: 'free',
  UserSubscriptionTier.vip: 'vip',
};

const _$UserRoleEnumMap = {UserRole.user: 'user', UserRole.admin: 'admin'};
