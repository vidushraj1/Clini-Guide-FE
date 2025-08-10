import 'api_client.dart';
import '../../core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

class ChatApiDataSource {
  final ApiClient _apiClient;
  ChatApiDataSource(this._apiClient);

  Future<Map<String, dynamic>> sendMessage(String userInput, String? sessionId, List<String>? symptoms, Map<String, dynamic> profileData) async {
    final body = {
      'userInput': userInput,
      if (sessionId != null) 'sessionId': sessionId,
      if (symptoms != null && symptoms.isNotEmpty) 'symptoms': symptoms,
      'profile': profileData,
    };
    if (kDebugMode) print("[ChatApiDataSource] POST Request: ${AppConstants.chatSendUrl} with body: ${body.keys}");

    final responseData = await _apiClient.post(
        AppConstants.chatSendUrl,
        body: body,
        timeout: AppConstants.aiTimeout
    );

    if (responseData is! Map<String, dynamic> ||
        responseData['ai_response'] == null ||
        responseData['session_id'] == null ||
        responseData['ai_message_id'] == null
    ) {
      throw Exception('Invalid API response format for sendMessage (missing required fields in data).');
    }
    return responseData;
  }

  Future<Map<String, dynamic>?> getSingleChatSession() async {
    const url = AppConstants.getSingleSessionUrl;
    if (kDebugMode) print("[ChatApiDataSource] GET Request: $url");
    try {
      final responseData = await _apiClient.get(url);

      if (responseData is! Map<String, dynamic>) {
        throw Exception('Invalid API response format for getSingleChatSession (expected map)');
      }

      final sessionField = responseData['session'];
      if (sessionField == null) {
        return null;
      } else if (sessionField is Map<String, dynamic>){
        return sessionField;
      } else {
        throw Exception('Invalid API response format for getSingleChatSession (unexpected session type)');
      }

    } catch (e) {
      if (kDebugMode) print("[ChatApiDataSource] Error fetching single session: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getChatSessionById(String sessionId) async {
    final url = AppConstants.getSessionByIdUrl(sessionId);
    if (kDebugMode) print("[ChatApiDataSource] GET Request: $url");
    final responseData = await _apiClient.get(url);

    if (responseData is! Map<String, dynamic> || responseData['session'] is! Map<String, dynamic>) {
      throw Exception('Invalid API response format for getChatSessionById (expected session map).');
    }
    return responseData['session'] as Map<String, dynamic>;
  }
}