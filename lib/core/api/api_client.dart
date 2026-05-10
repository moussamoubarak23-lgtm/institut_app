import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

/// ─────────────────────────────────────────────
/// 🌐 BASE URL (dynamique selon plateforme)
/// ─────────────────────────────────────────────
String getBaseUrl() {
  // 🌐 Web (Edge, Chrome…)
  if (kIsWeb) {
    return 'http://localhost:3000/api';
  }

  // 🤖 Android Emulator
  if (Platform.isAndroid) {
    return 'http://10.0.2.2:3000/api';
  }

  // 🍎 iOS / Desktop
  return 'http://localhost:3000/api';
}

/// ─────────────────────────────────────────────
/// 🔐 STORAGE KEYS
/// ─────────────────────────────────────────────
const _storage = FlutterSecureStorage();

const kAccessTokenKey = 'access_token';
const kRefreshTokenKey = 'refresh_token';

/// ─────────────────────────────────────────────
/// 🌐 DIO CLIENT
/// ─────────────────────────────────────────────
Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: getBaseUrl(),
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
      /// 📤 REQUEST
      onRequest: (options, handler) async {
        final token = await _storage.read(key: kAccessTokenKey);

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        handler.next(options);
      },

      /// ❌ ERROR (401 → refresh token)
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshed = await _tryRefreshToken(dio);

          if (refreshed) {
            final newToken =
                await _storage.read(key: kAccessTokenKey);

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
/// 🔄 REFRESH TOKEN
/// ─────────────────────────────────────────────
Future<bool> _tryRefreshToken(Dio dio) async {
  try {
    final refreshToken =
        await _storage.read(key: kRefreshTokenKey);

    if (refreshToken == null) return false;

    final response = await Dio().post(
      '${getBaseUrl()}/auth/refresh',
      data: {'refreshToken': refreshToken},
    );

    final newToken = response.data['accessToken'] as String;

    await _storage.write(
      key: kAccessTokenKey,
      value: newToken,
    );

    return true;
  } catch (_) {
    await _storage.delete(key: kAccessTokenKey);
    await _storage.delete(key: kRefreshTokenKey);

    return false;
  }
}

/// ─────────────────────────────────────────────
/// 🧩 PROVIDER
/// ─────────────────────────────────────────────
final dioProvider = Provider<Dio>((ref) {
  return createDio();
});