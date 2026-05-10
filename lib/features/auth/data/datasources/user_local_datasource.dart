import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../../domain/entities/user_entity.dart';

abstract interface class UserLocalDatasource {
  Future<void> saveUser(UserEntity user);
  Future<UserEntity?> getUser(String uid);
  Future<void> deleteUser(String uid);
}

class UserLocalDatasourceImpl implements UserLocalDatasource {
  static const String _boxName = 'user_profile_box';

  @override
  Future<void> saveUser(UserEntity user) async {
    final box = await Hive.openBox(_boxName);
    await box.put(user.uid, user.toJson());
  }

  @override
  Future<UserEntity?> getUser(String uid) async {
    final box = await Hive.openBox(_boxName);
    final data = box.get(uid);
    if (data == null) return null;
    
    // Hive stores it as a Map if it was saved as JSON
    try {
      final Map<String, dynamic> json = Map<String, dynamic>.from(data as Map);
      return UserEntity.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> deleteUser(String uid) async {
    final box = await Hive.openBox(_boxName);
    await box.delete(uid);
  }
}
