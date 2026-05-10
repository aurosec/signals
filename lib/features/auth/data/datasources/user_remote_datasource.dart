import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/domain/exceptions.dart';
import '../models/user_model.dart';

abstract interface class UserRemoteDatasource {
  Future<UserModel?> getUserProfile(String uid);
  Future<void> saveUserProfile(UserModel model);
  Stream<UserModel?> watchUserProfile(String uid);
  Future<void> updateDisplayName(String uid, String name);
  Future<void> updateFcmToken(String uid, String token);
}

class UserRemoteDatasourceImpl implements UserRemoteDatasource {
  final FirebaseFirestore _firestore;

  UserRemoteDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw ServerException('Error al obtener perfil: $e');
    }
  }

  @override
  Future<void> saveUserProfile(UserModel model) async {
    try {
      await _firestore
          .collection('users')
          .doc(model.uid)
          .set(model.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      throw ServerException('Error al guardar perfil: $e');
    }
  }

  @override
  Stream<UserModel?> watchUserProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    try {
      await _firestore.collection('users').doc(uid).update({'displayName': name});
    } catch (e) {
      throw ServerException('Error al actualizar nombre: $e');
    }
  }

  @override
  Future<void> updateFcmToken(String uid, String token) async {
    try {
      await _firestore.collection('users').doc(uid).update({'fcmToken': token});
    } catch (e) {
      throw ServerException('Error al actualizar token FCM: $e');
    }
  }
}
