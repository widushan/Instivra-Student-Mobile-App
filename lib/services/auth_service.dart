import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/api_config.dart';
import '../models/student_user.dart';
import 'api_client.dart';

class AuthService {
  static const String _tokenKey = 'instivra_student_sanctum_token';
  static const String _userKey = 'instivra_student_user_cache';

  late final ApiClient api;

  AuthService() {
    api = ApiClient(tokenProvider: getToken);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveSession(String token, StudentUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<StudentUser?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return StudentUser.fromJson(decoded);
      }
    } catch (_) {
      // Ignore corrupt local cache
    }
    return null;
  }

  /// Authenticates via POST /api/v1/auth/login and enforces role == 'student'.
  Future<StudentUser> login({
    required String email,
    required String password,
  }) async {
    final response = await api.post(
      ApiConfig.login,
      auth: false,
      body: {
        'email': email.trim(),
        'password': password,
        'device_name': 'instivra-student-mobile',
      },
    );

    final data = response['data'] as Map<String, dynamic>?;
    final token = data?['token']?.toString();
    final userJson = data?['user'] as Map<String, dynamic>?;

    if (token == null || token.isEmpty || userJson == null) {
      throw const ApiException('Unexpected response from authentication server.');
    }

    final user = StudentUser.fromJson(userJson);

    // Strictly enforce Student role on the Student Mobile App
    if (user.role != 'student') {
      try {
        await api.post(ApiConfig.logout, overrideToken: token);
      } catch (_) {
        // Best-effort token revocation
      }
      throw const ApiException(
        'This mobile app is exclusively for Students. Please sign in with a Student account created by your institute.',
        statusCode: 403,
      );
    }

    await _saveSession(token, user);
    return user;
  }

  /// Restores active Sanctum session via GET /api/v1/auth/me.
  Future<StudentUser?> restoreSession() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await api.get(ApiConfig.me);
      final data = response['data'] as Map<String, dynamic>?;
      final userJson = data?['user'] as Map<String, dynamic>?;
      if (userJson == null) {
        await clearSession();
        return null;
      }

      final user = StudentUser.fromJson(userJson);
      if (user.role != 'student') {
        await clearSession();
        return null;
      }

      await _saveSession(token, user);
      return user;
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await clearSession();
        return null;
      }
      // On transient offline network error, return cached student profile if present
      return getCachedUser();
    }
  }

  /// Updates the authenticated student's password via PUT /api/v1/auth/password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await api.put(
      ApiConfig.changePassword,
      body: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': confirmPassword,
      },
    );
  }

  /// Revokes current Sanctum token via POST /api/v1/auth/logout.
  Future<void> logout() async {
    try {
      await api.post(ApiConfig.logout);
    } catch (_) {
      // Ignore network error on logout
    } finally {
      await clearSession();
    }
  }
}
