import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/domain/exceptions.dart';

abstract interface class AuthRemoteDatasource {
  Stream<fb.User?> get authStateChanges;
  fb.User? get currentUser;
  Future<fb.User> loginWithEmail({required String email, required String password});
  Future<fb.User> registerWithEmail({required String email, required String password, String? displayName});
  Future<fb.User> signInWithGoogle();
  Future<fb.User> signInWithApple();
  Future<void> logout();
  Future<void> sendPasswordResetEmail(String email);
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  /// Web Client ID del proyecto Firebase (signalstrading-b1f8f)
  /// Necesario para que Android obtenga un idToken válido para Firebase Auth
  /// Se obtiene de: google-services.json → oauth_client → client_type: 3
  static const _serverClientId =
      '106438035215-2jt2ift35i1oqml43lobgiutg2iat6lh.apps.googleusercontent.com';

  AuthRemoteDatasourceImpl({
    fb.FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(
          serverClientId: kIsWeb ? null : _serverClientId,
          scopes: ['email', 'profile'],
        );

  @override
  Stream<fb.User?> get authStateChanges => _auth.authStateChanges();

  @override
  fb.User? get currentUser => _auth.currentUser;

  @override
  Future<fb.User> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Error de autenticación', code: e.code);
    }
  }

  @override
  Future<fb.User> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (displayName != null && displayName.isNotEmpty) {
        await credential.user!.updateDisplayName(displayName);
        await credential.user!.reload();
      }

      return _auth.currentUser!;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Error al registrar', code: e.code);
    }
  }

  @override
  Future<fb.User> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final googleProvider = fb.GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        final userCredential = await _auth.signInWithPopup(googleProvider);
        return userCredential.user!;
      }

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) throw const CancelledException();

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _auth.signInWithCredential(credential);
      return result.user!;
    } on CancelledException {
      rethrow;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Error con Google', code: e.code);
    } catch (e) {
      // Manejo específico del error de configuración SHA-1 / OAuth
      if (e.toString().contains('DEVELOPER_ERROR')) {
        throw const AuthException(
          'Error de configuración (SHA-1/OAuth). Verifica que:\n'
          '1. Tu SHA-1 esté en Firebase Console.\n'
          '2. Hayas bajado el google-services.json DESPUÉS de poner el SHA-1.\n'
          '3. Google Sign-In esté habilitado en Auth methods.',
          code: 'developer-error',
        );
      }
      throw AuthException('Error al iniciar con Google: $e');
    }
  }

  @override
  Future<fb.User> signInWithApple() async {
    // Este método se implementará en la Fase 10 
    // Requiere el paquete sign_in_with_apple
    throw const AuthException(
      'Apple Sign-In aún no está configurado para esta plataforma.',
      code: 'not-implemented',
    );
  }

  @override
  Future<void> logout() async {
    await Future.wait([
      _googleSignIn.signOut(),
      _auth.signOut(),
    ]);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Error', code: e.code);
    }
  }
}
