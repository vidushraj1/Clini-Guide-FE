import 'api_client.dart';
import '../../core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

class FeedbackApiDataSource {
  final ApiClient _apiClient;

  FeedbackApiDataSource(this._apiClient);

  Future<dynamic> submitFeedback({
    required String sessionId,
    required String messageId,
    required String thumbs,
    String? comment,
    String? reason,
  }) async {
    final body = {
      'sessionId': sessionId,
      'messageId': messageId,
      'thumbs': thumbs,
      if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    };
    if (kDebugMode) print("[FeedbackApiDataSource] POST Request: ${AppConstants.submitFeedbackUrl} with body: ${body.keys}");

    final responseData = await _apiClient.post(AppConstants.submitFeedbackUrl, body: body);

    if (kDebugMode) print("[FeedbackApiDataSource] Submit Feedback Response Data: $responseData");
    return responseData;
  }
}