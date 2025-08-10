import '../datasources/feedback_api_datasource.dart';
import 'package:flutter/foundation.dart';

abstract class FeedbackRepository {
  Future<void> submitFeedback({
    required String sessionId,
    required String messageId,
    required String thumbs,
    String? comment,
    String? reason,
  });
}

class FeedbackRepositoryImpl implements FeedbackRepository {
  final FeedbackApiDataSource _feedbackApiDataSource;

  FeedbackRepositoryImpl(this._feedbackApiDataSource);

  @override
  Future<void> submitFeedback({
    required String sessionId,
    required String messageId,
    required String thumbs,
    String? comment,
    String? reason,
  }) async {
    try {
      await _feedbackApiDataSource.submitFeedback(
        sessionId: sessionId,
        messageId: messageId,
        thumbs: thumbs,
        comment: comment,
        reason: reason,
      );
      if (kDebugMode) print("[FeedbackRepo] Feedback submitted successfully for message $messageId.");
    } catch (e) {
      if (kDebugMode) print('[FeedbackRepo] Error submitting feedback for message $messageId: $e');
      rethrow;
    }
  }
}