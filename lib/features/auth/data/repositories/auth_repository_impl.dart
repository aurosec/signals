import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _authRemote;
  final UserRemoteDatasource _userRemote;

  AuthRepositoryImpl(this._authRemote, this._userRemote);

  @override
  Stream<UserEntity?> get authStateChanges {
    // ✅ CORRECTO: El estado de auth solo depende de Firebase
    return _authRemote.authStateChanges.map((fbUser) {
      if (fbUser == null) return null;
      return UserModel.fromFirebaseUser(fbUser).toEntity();
    });
  }

  @override
  UserEntity? get currentUser {
    final fbUser = _authRemote.currentUser;
    if (fbUser == null) return null;
    return UserModel.fromFirebaseUser(fbUser).toEntity();
  }

  @override
  Future<UserEntity> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final fbUser = await _authRemote.loginWithEmail(email: email, password: password);
    final profile = await _fetchOrCreateProfile(fbUser);
    return profile.toEntity();
  }

  @override
  Future<UserEntity> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final fbUser = await _authRemote.registerWithEmail(
      email: email, 
      password: password, 
      displayName: displayName,
    );
    
    // Al registrar, creamos el perfil explícitamente
    final model = UserModel(
      uid: fbUser.uid,
      email: fbUser.email ?? '',
      displayName: displayName,
      createdAt: DateTime.now(),
    );
    await _userRemote.saveUserProfile(model);
    return model.toEntity();
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final fbUser = await _authRemote.signInWithGoogle();
    final profile = await _fetchOrCreateProfile(fbUser);
    return profile.toEntity();
  }

  @override
  Future<UserEntity> signInWithApple() async {
    // Pendiente fase 10
    throw UnimplementedError();
  }

  @override
  Future<void> logout() => _authRemote.logout();

  @override
  Future<void> sendPasswordResetEmail(String email) => 
      _authRemote.sendPasswordResetEmail(email);

  // ─── Helpers ──────────────────────────────────────────

  Future<UserModel> _fetchOrCreateProfile(dynamic fbUser) async {
    final profile = await _userRemote.getUserProfile(fbUser.uid);
    if (profile != null) return profile;

    // Crear perfil por defecto si no existe
    final newModel = UserModel(
      uid: fbUser.uid,
      email: fbUser.email ?? '',
      displayName: fbUser.displayName,
      photoURL: fbUser.photoURL,
      createdAt: DateTime.now(),
    );
    await _userRemote.saveUserProfile(newModel);
    return newModel;
  }
}
