import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../datasources/auth_api_datasource.dart';
import '../models/user_model.dart';

class AuthResult {
  final UserModel user;
  final String token;
  AuthResult({required this.user, required this.token});
}

abstract class AuthRepository {
  Future<AuthResult> login(String email, String password);
  Future<AuthResult> register(String email, String password, String role, Map<String, dynamic>? profileData);
  Future<void> logout();
  Future<String?> getToken();
  Future<String?> getUserId();
  Future<String?> getUserRole();
  Future<bool> hasToken();
  Future<void> deleteAccount();
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiDataSource _authApiDataSource;

  AuthRepositoryImpl(this._authApiDataSource);

  Future<SharedPreferences> _getPrefs() async => await SharedPreferences.getInstance();

  Future<void> _storeAuthData(String token, String userId, String userRole) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setString(AppConstants.tokenKey, token);
      await prefs.setString(AppConstants.userIdKey, userId);
      await prefs.setString(AppConstants.userRoleKey, userRole);
      if (kDebugMode) print("[AuthRepo] Stored auth data (Token: ******, UserID: $userId, Role: $userRole)");
    } catch (e) { print("[AuthRepo] Error storing auth data: $e"); }
  }

  Future<void> _clearAuthData() async {
    try {
      final prefs = await _getPrefs();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userIdKey);
      await prefs.remove(AppConstants.userRoleKey);
      if (kDebugMode) print("[AuthRepo] Cleared auth data from SharedPreferences.");
    } catch (e) { print("[AuthRepo] Error clearing auth data: $e"); }
  }


  @override
  Future<AuthResult> login(String email, String password) async {
    try {
      final responseData = await _authApiDataSource.login(email, password);
      final user = UserModel.fromJson(responseData['user'] as Map<String, dynamic>);
      final token = responseData['token'] as String;
      await _storeAuthData(token, user.id, user.role);
      return AuthResult(user: user, token: token);
    } catch (e) { if (kDebugMode) print("[AuthRepo] Login failed: $e"); rethrow; }
  }

  @override
  Future<AuthResult> register(String email, String password, String role, Map<String, dynamic>? profileData) async {
    try {
      final responseData = await _authApiDataSource.register(email, password, role, profileData);
      final user = UserModel.fromJson(responseData['user'] as Map<String, dynamic>);
      final token = responseData['token'] as String;
      await _storeAuthData(token, user.id, user.role);
      return AuthResult(user: user, token: token);
    } catch (e) { if (kDebugMode) print("[AuthRepo] Registration failed: $e"); rethrow; }
  }

  @override
  Future<void> logout() async { await _clearAuthData(); }

  @override
  Future<String?> getToken() async { try { final p = await _getPrefs(); return p.getString(AppConstants.tokenKey); } catch (_) { return null; } }

  @override
  Future<String?> getUserId() async { try { final p = await _getPrefs(); return p.getString(AppConstants.userIdKey); } catch (_) { return null; } }

  @override
  Future<String?> getUserRole() async { try { final p = await _getPrefs(); return p.getString(AppConstants.userRoleKey); } catch (_) { return null; } }

  @override
  Future<bool> hasToken() async { final token = await getToken(); return token != null && token.isNotEmpty; }

  @override
  Future<void> deleteAccount() async {
    try {
      await _authApiDataSource.deleteAccount();
      if (kDebugMode) print("[AuthRepo] Delete account API call successful.");
    } catch (e) {
      if (kDebugMode) print("[AuthRepo] Delete account failed: $e");
      rethrow;
    }
  }
}