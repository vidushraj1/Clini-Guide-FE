import 'package:equatable/equatable.dart';
import 'message_model.dart';

class ChatSessionModel extends Equatable {
  final String id;
  final String userId;
  final List<MessageModel> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatSessionModel({
    required this.id,
    required this.userId,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> msgListRaw = json['messages'] as List<dynamic>? ?? [];
    final List<MessageModel> parsedMessages = [];
    for (var msgJson in msgListRaw) {
      if (msgJson is Map<String, dynamic>) {
        try {
          parsedMessages.add(MessageModel.fromJson(msgJson));
        } catch (e) {
          print("[ChatSessionModel] Error parsing message in session ${json['_id']}: $e. Message data: $msgJson");
        }
      }
    }

    String extractedUserId = 'unknown_user_id';
    if (json['userId'] is Map<String, dynamic>) {
      extractedUserId = (json['userId'] as Map<String, dynamic>)['_id'] as String? ?? 'unknown_user_id';
    } else if (json['userId'] is String) {
      extractedUserId = json['userId'];
    }

    DateTime parseDateTime(String? dateString) {
      if (dateString != null) {
        return DateTime.tryParse(dateString) ?? DateTime(2000);
      }
      return DateTime(2000);
    }

    return ChatSessionModel(
      id: json['_id'] as String? ?? 'unknown_session_id_${DateTime.now().millisecondsSinceEpoch}',
      userId: extractedUserId,
      messages: parsedMessages,
      createdAt: parseDateTime(json['createdAt'] as String?),
      updatedAt: parseDateTime(json['updatedAt'] as String?),
    );
  }


  @override
  List<Object?> get props => [id, userId, messages, createdAt, updatedAt];
}