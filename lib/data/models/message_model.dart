// flutter-app/lib/data/models/message_model.dart
import 'package:equatable/equatable.dart';

// Enum to represent the sender of a message
enum Sender { user, ai }

// Model for feedback provided by a doctor on an AI message
class FeedbackModel extends Equatable {
  final String doctorId;
  final String thumbs; // 'up' or 'down'
  final String? comment;
  final String? reason;
  final DateTime timestamp;

  const FeedbackModel({required this.doctorId, required this.thumbs, this.comment, this.reason, required this.timestamp});

  // Factory constructor to parse feedback data from JSON
  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(String? dateString) { return DateTime.tryParse(dateString ?? '') ?? DateTime.now();}
    return FeedbackModel(
      doctorId: json['doctorId'] as String? ?? 'unknown_doctor_id',
      thumbs: json['thumbs'] as String? ?? 'unknown',
      comment: json['comment'] as String?,
      reason: json['reason'] as String?,
      timestamp: parseDateTime(json['timestamp'] as String?),
    );
  }

  // Method to convert feedback model to JSON
  Map<String, dynamic> toJson() => {
    'doctorId': doctorId, 'thumbs': thumbs,
    if (comment != null) 'comment': comment,
    if (reason != null) 'reason': reason,
    'timestamp': timestamp.toIso8601String()
  };

  @override List<Object?> get props => [doctorId, thumbs, comment, reason, timestamp];
}

// Model for the structured details received within the AI's response object
class AiResponseDetails extends Equatable {
  final String? reasoning;
  final String? nextQuestion;
  final String? diagnosis;
  final String? medicationSuggestion;
  final String? severityAssessment;
  final String? action;
  final String? fullText;       // Raw text from LLM
  final String? responseText;   // Potentially pre-formatted text from backend (might be null now)

  const AiResponseDetails({
    this.reasoning, this.nextQuestion, this.diagnosis,
    this.medicationSuggestion, this.severityAssessment, this.action,
    this.fullText, this.responseText,
  });

  // Factory constructor to parse AI details from JSON
  factory AiResponseDetails.fromJson(Map<String, dynamic> json) {
    return AiResponseDetails(
      reasoning: json['reasoning'] as String?,
      nextQuestion: json['next_question'] as String?,
      diagnosis: json['diagnosis'] as String?,
      medicationSuggestion: json['medication_suggestion'] as String?,
      severityAssessment: json['severity_assessment'] as String?,
      action: json['action'] as String?,
      fullText: json['full_text'] as String?, // Expect this from backend
      responseText: json['response_text'] as String?, // Might be null
    );
  }

  // Method to convert AI details to JSON (mainly for debugging/storage)
  Map<String, dynamic> toJson() => {
    if (reasoning != null) 'reasoning': reasoning,
    if (nextQuestion != null) 'next_question': nextQuestion,
    if (diagnosis != null) 'diagnosis': diagnosis,
    if (medicationSuggestion != null) 'medication_suggestion': medicationSuggestion,
    if (severityAssessment != null) 'severity_assessment': severityAssessment,
    if (action != null) 'action': action,
    if (fullText != null) 'full_text': fullText,
    if (responseText != null) 'response_text': responseText,
  };

  @override List<Object?> get props => [
    reasoning, nextQuestion, diagnosis, medicationSuggestion,
    severityAssessment, action, fullText, responseText
  ];
}

// Main model representing a single chat message
class MessageModel extends Equatable {
  final String id;
  final Sender sender;
  final String content; // For user messages, or potentially fallback for AI
  final DateTime timestamp;
  final FeedbackModel? feedback; // Optional feedback subdocument
  final AiResponseDetails? aiResponseDetails; // Optional structured details for AI messages
  final bool isOptimistic; // Client-side flag for UI state

  // --- Explanation Fields (Keep for future use, needed for compilation if referenced) ---
  final Map<String, dynamic>? explanation;
  final bool isExplanationLoading;
  // --- End Explanation Fields ---

  const MessageModel({
    required this.id,
    required this.sender,
    required this.content, // This might just hold the raw full_text for AI now
    required this.timestamp,
    this.feedback,
    this.aiResponseDetails, // Holds the object with full_text, reasoning, etc.
    this.isOptimistic = false,
    // Add explanation fields to constructor
    this.explanation,
    this.isExplanationLoading = false,
  });

  // Factory constructor to parse JSON message data received from the backend API
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(String? dateString) { return DateTime.tryParse(dateString ?? '') ?? DateTime.now(); }

    // Parse the aiResponseDetails object if present
    final aiDetailsMap = json['aiResponseDetails'];
    AiResponseDetails? parsedAiDetails;
    if (aiDetailsMap != null && aiDetailsMap is Map<String, dynamic>) {
      try {
        parsedAiDetails = AiResponseDetails.fromJson(aiDetailsMap);
      } catch (e) {
        print("Error parsing AiResponseDetails: $e");
        // Assign null or a default AiResponseDetails with error info if needed
        parsedAiDetails = null;
      }
    }

    return MessageModel(
      id: json['_id'] as String? ?? 'error_id_${DateTime.now().millisecondsSinceEpoch}',
      sender: (json['sender'] as String?) == 'ai' ? Sender.ai : Sender.user,
      // For AI messages, content might just be the aiResponseDetails.responseText or fullText
      // For simplicity, let's ensure `content` always holds *some* text displayable as fallback
      content: json['content'] as String? ?? parsedAiDetails?.responseText ?? parsedAiDetails?.fullText ?? '[No Content]',
      timestamp: parseDateTime(json['timestamp'] as String?),
      feedback: json['feedback'] != null && json['feedback'] is Map<String, dynamic>
          ? FeedbackModel.fromJson(json['feedback'] as Map<String, dynamic>)
          : null,
      // Assign the parsed details object
      aiResponseDetails: parsedAiDetails,
      isOptimistic: false, // Default when parsing from backend
      // Explanation fields default to null/false when parsing from JSON
      explanation: json['explanation'] as Map<String, dynamic>?, // Allow loading if stored (unlikely)
      isExplanationLoading: false,
    );
  }

  // Helper property to determine if feedback can be given
  bool get canGiveFeedback => sender == Sender.ai && feedback == null;

  // Helper property to determine if explanation can be requested
  // Requires explanation field to exist
  bool get canRequestExplanation => sender == Sender.ai && explanation == null && !isExplanationLoading;


  // Creates a copy of the message with optional updated fields
  MessageModel copyWith({
    String? id,
    Sender? sender,
    String? content,
    DateTime? timestamp,
    FeedbackModel? feedback,
    bool clearFeedback = false,
    AiResponseDetails? aiResponseDetails, // Allow updating details object
    bool? isOptimistic,
    Map<String, dynamic>? explanation, // Add explanation param
    bool? isExplanationLoading,       // Add loading state param
    bool clearExplanation = false,    // Add flag to clear explanation
  }) {
    return MessageModel(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      aiResponseDetails: aiResponseDetails ?? this.aiResponseDetails,
      isOptimistic: isOptimistic ?? this.isOptimistic,
      explanation: clearExplanation ? null : (explanation ?? this.explanation),
      isExplanationLoading: isExplanationLoading ?? this.isExplanationLoading,
    );
  }


  @override
  List<Object?> get props => [
    id,
    sender,
    content,
    timestamp,
    feedback,
    aiResponseDetails,
    isOptimistic,
    explanation, // Add to props
    isExplanationLoading, // Add to props
  ];
}