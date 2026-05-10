import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import '../api/api_client.dart';

/// ─────────────────────────────────────────────
/// 🔐 STORAGE
/// ─────────────────────────────────────────────
const _storage = FlutterSecureStorage();

/// ─────────────────────────────────────────────
/// 📊 AUTH STATUS
/// ─────────────────────────────────────────────
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// ─────────────────────────────────────────────
/// 🧠 AUTH STATE
/// ─────────────────────────────────────────────
class AuthState {
  final AuthStatus status;
  final String? errorMessage;

  const AuthState({
    required this.status,
    this.errorMessage,
  });
}

/// ─────────────────────────────────────────────
/// ⚙️ AUTH NOTIFIER
/// ─────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  final Dio _dio;

  AuthNotifier(this._dio)
      : super(const AuthState(status: AuthStatus.initial));

  /// ───────────────────────────────────────────
  /// 🔍 CHECK AUTH (au démarrage)
  /// ───────────────────────────────────────────
  Future<void> checkAuth() async {
    final token = await _storage.read(key: kAccessTokenKey);

    state = AuthState(
      status: token != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated,
    );
  }

  /// ───────────────────────────────────────────
  /// 🔐 LOGIN (Firebase → Backend)
  /// ───────────────────────────────────────────
  Future<void> login(String email, String password) async {
    state = const AuthState(status: AuthStatus.loading);

    try {
      /// 1️⃣ Firebase Auth
      final cred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final idToken = await cred.user!.getIdToken();

      /// 2️⃣ Backend JWT
      final res = await _dio.post(
        '/auth/firebase-login',
        data: {'idToken': idToken},
      );

      final data = res.data as Map<String, dynamic>;

      /// 3️⃣ Save tokens
      await _storage.write(
        key: kAccessTokenKey,
        value: data['accessToken'] as String,
      );

      await _storage.write(
        key: kRefreshTokenKey,
        value: data['refreshToken'] as String,
      );

      state = const AuthState(status: AuthStatus.authenticated);
    } on FirebaseAuthException catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _firebaseError(e.code),
      );
    } catch (e) {
      state = const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Erreur de connexion au serveur',
      );
    }
  }

  /// ───────────────────────────────────────────
  /// 🚪 LOGOUT
  /// ───────────────────────────────────────────
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    await _storage.delete(key: kAccessTokenKey);
    await _storage.delete(key: kRefreshTokenKey);

    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// ───────────────────────────────────────────
  /// ⚠️ FIREBASE ERRORS
  /// ───────────────────────────────────────────
  String _firebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Aucun compte avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'invalid-email':
        return 'Email invalide';
      case 'user-disabled':
        return 'Compte désactivé';
      default:
        return 'Erreur : $code';
    }
  }
}

/// ─────────────────────────────────────────────
/// 🧩 PROVIDER
/// ─────────────────────────────────────────────
final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(dioProvider));
});