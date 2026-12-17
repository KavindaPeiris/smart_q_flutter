import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_client.dart';
import '../api/api_config.dart';
import '../models/session.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

final sessionProvider =
    StateNotifierProvider<SessionNotifier, AppSession?>((ref) {
  return SessionNotifier(ref.watch(authRepositoryProvider));
});

class AuthRepository {
  final ApiClient _api;
  final _storage = const FlutterSecureStorage();
  static const _sessionKey = 'sq_session_json';
  static const _tokenKey = 'sq_token';

  AuthRepository(this._api);

  Future<AppSession?> loadSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null) return null;
    try {
      final s = AppSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (s.token != null) _api.setAuthToken(s.token);
      return s;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(AppSession session) async {
    await _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));
    if (session.token != null) {
      await _storage.write(key: _tokenKey, value: session.token);
      _api.setAuthToken(session.token);
    }
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _sessionKey);
    await _storage.delete(key: _tokenKey);
    _api.setAuthToken(null);
    _api.setSessionCookie(null);
  }

  /// Login step 1 — network error does NOT block UI when demoMode is true.
  Future<({bool ok, String? error})> loginWithPassword({
    required UserRole role,
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return (ok: false, error: 'Email and password required');
    }

    try {
      final res = await _api.dio.post(
        ApiConfig.loginOtp,
        data: {
          'action': 'start',
          'role': role.apiValue,
          'email': email.trim(),
          'password': password,
        },
        options: Options(
          validateStatus: (s) => s != null && s < 500,
          followRedirects: false,
        ),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        return (ok: true, error: null);
      }
      if (res.statusCode == 401 || res.statusCode == 403) {
        // Real server rejected credentials
        if (!ApiConfig.demoMode) {
          return (ok: false, error: 'Invalid email or password');
        }
      }
      // Any other response → still go to OTP in demo
      return (ok: true, error: null);
    } on DioException catch (e) {
      print('[Auth] login DioException: ${e.type} | ${e.message}');
      // ★ THIS is the fix: do not show red timeout error
      if (ApiConfig.demoMode) {
        return (ok: true, error: null);
      }
      return (
        ok: false,
        error: 'Cannot reach server: ${ApiConfig.baseUrl}\n${e.type}',
      );
    }
  }

  Future<({AppSession? session, String? error})> verifyOtp({
    required UserRole role,
    required String email,
    required String otp,
  }) async {
    final code = otp.trim();

    try {
      final res = await _api.dio.post(
        ApiConfig.loginOtp,
        data: {
          'action': 'verify',
          'role': role.apiValue,
          'email': email.trim(),
          'otp': code,
        },
        options: Options(validateStatus: (s) => s != null && s < 500),
      );

      if (res.statusCode == 200 && res.data is Map) {
        final data = res.data as Map<String, dynamic>;
        if (data['ok'] == true && data['session'] != null) {
          final session = AppSession.fromJson(
            Map<String, dynamic>.from(data['session'] as Map),
          );
          await saveSession(session);
          return (session: session, error: null);
        }
      }
    } on DioException catch (e) {
      print('[Auth] otp DioException: ${e.type} | ${e.message}');
    }

    // Demo login
    if (ApiConfig.demoMode && (code == '123456' || code.isEmpty)) {
      final demo = AppSession(
        role: role,
        id: 1,
        name: email.contains('@') ? email.split('@').first : email,
        email: email,
        businessId: 1,
        counterId: role == UserRole.staff ? 1 : null,
        token: 'demo-token',
      );
      await saveSession(demo);
      return (session: demo, error: null);
    }

    return (session: null, error: 'Invalid OTP. Demo code: 123456');
  }

  Future<void> logout() async => clearSession();

  Future<String> getLang() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('lang') ?? 'en';
  }

  Future<void> setLang(String lang) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', lang);
  }
}

class SessionNotifier extends StateNotifier<AppSession?> {
  final AuthRepository _repo;

  SessionNotifier(this._repo) : super(null) {
    _init();
  }

  Future<void> _init() async {
    state = await _repo.loadSession();
  }

  Future<void> setSession(AppSession s) async {
    await _repo.saveSession(s);
    state = s;
  }

  Future<void> logout() async {
    await _repo.logout();
    state = null;
  }

  Future<void> refresh() async {
    state = await _repo.loadSession();
  }
}
