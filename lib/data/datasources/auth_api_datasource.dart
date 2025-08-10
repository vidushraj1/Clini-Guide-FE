import 'api_client.dart';
import '../../core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

class AuthApiDataSource {
  final ApiClient _apiClient;
  AuthApiDataSource(this._apiClient);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final body = {'email': email, 'password': password};
    final responseData = await _apiClient.post(AppConstants.loginUrl, body: body);
    if (responseData is! Map<String, dynamic> || responseData['user'] == null || responseData['token'] == null) {
      throw Exception('Invalid login response structure from server (missing user or token in data).');
    }
    return responseData;
  }

  Future<Map<String, dynamic>> register(String email, String password, String role, Map<String, dynamic>? profileData) async {
    final body = {
      'email': email,
      'password': password,
      'role': role,
      if (profileData != null && profileData.isNotEmpty) 'profile': profileData,
    };
    final responseData = await _apiClient.post(AppConstants.registerUrl, body: body);
    if (responseData is! Map<String, dynamic> || responseData['user'] == null || responseData['token'] == null) {
      throw Exception('Invalid registration response structure from server (missing user or token in data).');
    }
    return responseData;
  }

  Future<dynamic> deleteAccount() async {
    if (kDebugMode) print("[AuthApiDataSource] DELETE Request: ${AppConstants.profileUrl}");
    final responseData = await _apiClient.delete(AppConstants.profileUrl);
    if (kDebugMode) print("[AuthApiDataSource] Delete Account Response Data: $responseData");
    return responseData;
  }
}