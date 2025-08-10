import 'api_client.dart';
import '../../core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

class UserApiDataSource {
  final ApiClient _apiClient;

  UserApiDataSource(this._apiClient);

  Future<Map<String, dynamic>> getUserProfile() async {
    if (kDebugMode) print("[UserApiDataSource] GET Request: ${AppConstants.profileUrl}");
    final responseData = await _apiClient.get(AppConstants.profileUrl);

    if (responseData is! Map<String, dynamic> ||
        responseData['user'] == null ||
        responseData['user'] is! Map<String, dynamic>) {
      throw Exception('Invalid user profile response structure from server (missing "user" object in data).');
    }
    return responseData['user'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateUserProfile(Map<String, dynamic> profileUpdateData) async {
    if (kDebugMode) print("[UserApiDataSource] PUT Request: ${AppConstants.profileUrl} with body keys: ${profileUpdateData.keys}");
    final responseData = await _apiClient.put(AppConstants.profileUrl, body: profileUpdateData);

    if (responseData is! Map<String, dynamic> ||
        responseData['user'] == null ||
        responseData['user'] is! Map<String, dynamic>) {
      throw Exception('Invalid update profile response structure from server (missing "user" object in data).');
    }
    return responseData['user'] as Map<String, dynamic>;
  }
}