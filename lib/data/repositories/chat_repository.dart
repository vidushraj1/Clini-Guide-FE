import 'package:flutter/foundation.dart';
import '../models/message_model.dart';
import '../models/chat_session_model.dart';
import '../datasources/chat_api_datasource.dart';

class SendMessageResult {
  final AiResponseDetails aiResponseDetails;
  final String sessionId;
  final String aiMessageId;

  SendMessageResult({
    required this.aiResponseDetails,
    required this.sessionId,
    required this.aiMessageId,
  });
}


abstract class ChatRepository {
  Future<SendMessageResult> sendMessage(String userInput, String? sessionId, List<String>? symptoms, Map<String, dynamic> profileData);
  Future<ChatSessionModel?> getOrCreateSingleChatSession();
  Future<ChatSessionModel> getChatSessionById(String sessionId);
}

class ChatRepositoryImpl implements ChatRepository {
  final ChatApiDataSource chatApiDataSource;

  ChatRepositoryImpl(this.chatApiDataSource);

  @override
  Future<SendMessageResult> sendMessage(String userInput, String? sessionId, List<String>? symptoms, Map<String, dynamic> profileData) async {
    try {
      final result = await chatApiDataSource.sendMessage(userInput, sessionId, symptoms, profileData);

      final aiResponseMap = result['ai_response'] as Map<String, dynamic>?;
      final receivedSessionId = result['session_id'] as String?;
      final receivedAiMessageId = result['ai_message_id'] as String?;

      if (aiResponseMap == null || receivedSessionId == null || receivedAiMessageId == null) {
        throw Exception('Invalid response structure from sendMessage API (missing required fields in data)');
      }

      final aiDetails = AiResponseDetails.fromJson(aiResponseMap);

      return SendMessageResult(
          aiResponseDetails: aiDetails,
          sessionId: receivedSessionId,
          aiMessageId: receivedAiMessageId
      );
    } catch (e) {
      if (kDebugMode) print('[ChatRepo] Error in sendMessage: $e');
      rethrow;
    }
  }

  @override
  Future<ChatSessionModel?> getOrCreateSingleChatSession() async {
    try {
      final sessionData = await chatApiDataSource.getSingleChatSession();

      if (sessionData != null) {
        try {
          return ChatSessionModel.fromJson(sessionData);
        } catch (parseError) {
          print("[ChatRepo] Error parsing single chat session data: $parseError");
          throw Exception("Failed to parse chat session data received from server.");
        }
      } else {
        return null;
      }
    } catch (e) {
      if (kDebugMode) print('[ChatRepo] Error in getOrCreateSingleChatSession: $e');
      rethrow;
    }
  }

  @override
  Future<ChatSessionModel> getChatSessionById(String sessionId) async {
    try {
      final sessionData = await chatApiDataSource.getChatSessionById(sessionId);
      try {
        return ChatSessionModel.fromJson(sessionData);
      } catch (parseError) {
        print("[ChatRepo] Error parsing session data for ID $sessionId: $parseError");
        throw Exception("Failed to parse chat session data for ID $sessionId.");
      }
    } catch (e) {
      if (kDebugMode) print('[ChatRepo] Error in getChatSessionById ($sessionId): $e');
      rethrow;
    }
  }
}