import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ─────────────────────────────────────────────
/// 🌐 BASE URL BACKEND
/// ─────────────────────────────────────────────

/// ⚠️ IMPORTANT :
/// - 10.0.2.2 = émulateur Android
/// - IP locale = vrai téléphone
/// - URL Railway = production

const String kBaseUrl = 'http://10.0.2.2:3000/api';
// const String kBaseUrl = 'http://192.168.1.235:3000/api';
// const String kBaseUrl = 'https://ton-app.railway.app/api';

/// ─────────────────────────────────────────────
/// 🔐 STORAGE KEYS
/// ─────────────────────────────────────────────

const _storage = FlutterSecureStorage();

const String kAccessTokenKey = 'access_token';
const String kRefreshTokenKey = 'refresh_token';

/// ─────────────────────────────────────────────
/// 🚀 DIO CLIENT FACTORY
/// ─────────────────────────────────────────────

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: kBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  /// ───────────────────────────────────────────
  /// 🔁 INTERCEPTORS
  /// ───────────────────────────────────────────

  dio.interceptors.add(
    InterceptorsWrapper(
      /// ➜ Ajout automatique du JWT
      onRequest: (options, handler) async {
        final token = await _storage.read(key: kAccessTokenKey);

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        handler.next(options);
      },

      /// ➜ Gestion automatique du 401 (token expiré)
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;

        if (statusCode == 401) {
          final refreshed = await _tryRefreshToken();

          if (refreshed) {
            final newToken = await _storage.read(key: kAccessTokenKey);

            error.requestOptions.headers['Authorization'] =
                'Bearer $newToken';

            final response = await dio.fetch(error.requestOptions);
            return handler.resolve(response);
          }
        }

        handler.next(error);
      },
    ),
  );

  return dio;
}

/// ─────────────────────────────────────────────
/// 🔄 REFRESH TOKEN LOGIC
/// ─────────────────────────────────────────────

Future<bool> _tryRefreshToken() async {
  try {
    final refreshToken = await _storage.read(key: kRefreshTokenKey);

    if (refreshToken == null) return false;

    final response = await Dio().post(
      '$kBaseUrl/auth/refresh',
      data: {'refreshToken': refreshToken},
    );

    final newToken = response.data['accessToken'] as String;

    await _storage.write(key: kAccessTokenKey, value: newToken);

    return true;
  } catch (_) {
    /// ❌ Refresh échoué → logout propre
    await _storage.delete(key: kAccessTokenKey);
    await _storage.delete(key: kRefreshTokenKey);

    return false;
  }
}

/// ─────────────────────────────────────────────
/// 🧠 RIVERPOD PROVIDER
/// ─────────────────────────────────────────────

final dioProvider = Provider<Dio>((ref) {
  return createDio();
});