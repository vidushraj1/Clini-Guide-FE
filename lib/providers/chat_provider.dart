import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:math';
import '../data/models/message_model.dart';
import '../data/repositories/chat_repository.dart';
import '../data/repositories/feedback_repository.dart';
import 'auth_provider.dart';
import 'user_profile_provider.dart';

class _ChatLogger {
  static const _prefix = "[ChatProvider]";
  void log(String msg) { if (kDebugMode) print("$_prefix $msg"); }
  void logError(String msg, [dynamic e]) { if (kDebugMode) print("$_prefix [ERROR] $msg ${e ?? ''}"); }
  void logWarning(String msg) { if (kDebugMode) print("$_prefix [WARN] $msg"); }
}
final _logger = _ChatLogger();

enum ChatScreenState {
  initial,
  loadingSession,
  loadingAIResponse,
  loaded,
  error
}

class ChatProvider with ChangeNotifier {
  final ChatRepository _chatRepository;
  final FeedbackRepository _feedbackRepository;
  final AuthProvider _authProvider;
  final UserProfileProvider _userProfileProvider;

  ChatScreenState _state = ChatScreenState.initial;
  ChatScreenState get state => _state;

  List<MessageModel> _messages = [];
  List<MessageModel> get messages => List.unmodifiable(_messages);

  String? _currentSessionId;
  String? get currentSessionId => _currentSessionId;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ChatProvider(
      this._chatRepository,
      this._feedbackRepository,
      this._authProvider, {
        required UserProfileProvider userProfileProvider,
      }) : _userProfileProvider = userProfileProvider {
    _authProvider.addListener(_onAuthStateChanged);
    _loadInitialSessionIfNeeded();
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    _logger.log("Auth state changed to: ${_authProvider.authStatus}");
    if (_authProvider.authStatus == AuthStatus.authenticated) {
      loadOrCreateSingleChatSession();
    } else {
      _clearChatState();
    }
  }

  void _clearChatState() {
    if (_messages.isNotEmpty || _currentSessionId != null || _errorMessage != null || _state != ChatScreenState.initial) {
      _messages = [];
      _currentSessionId = null;
      _errorMessage = null;
      _state = ChatScreenState.initial;
      notifyListeners();
      _logger.log('Chat state cleared due to logout/unauthentication.');
    }
  }


  void _loadInitialSessionIfNeeded() {
    if (_authProvider.authStatus == AuthStatus.authenticated && _state == ChatScreenState.initial) {
      _logger.log("Initial session load required for authenticated user.");
      loadOrCreateSingleChatSession();
    }
  }

  void _setState(ChatScreenState newState) {
    if (_state != newState) {
      _logger.log("State changing: $_state -> $newState");
      _state = newState;
      notifyListeners();
    } else if (newState == ChatScreenState.error && _errorMessage != null) {
      notifyListeners();
    }
  }

  void _clearErrors() {
    bool needsNotify = false;
    if (_errorMessage != null) {
      _errorMessage = null;
      needsNotify = true;
    }

    if (_state == ChatScreenState.error) {
      _state = ChatScreenState.loaded;
      needsNotify = true;
    }
    if (needsNotify) {
      notifyListeners();
    }
  }

  void _handleError(String message, {ChatScreenState targetErrorState = ChatScreenState.error}) {
    _errorMessage = message.replaceFirst("Exception: ", "");
    _state = targetErrorState;
    notifyListeners();
  }

  Future<void> loadOrCreateSingleChatSession() async {
    if (_authProvider.authStatus != AuthStatus.authenticated) {
      _logger.logError("Cannot load chat: User not authenticated.");
      _clearChatState();
      return;
    }
    if (_state == ChatScreenState.loadingSession || _state == ChatScreenState.loadingAIResponse) {
      _logger.log("Skipping session load: Already in a loading state ($_state).");
      return;
    }

    _setState(ChatScreenState.loadingSession);
    _clearErrors();
    _logger.log('Attempting to load/create single chat session...');

    try {
      final singleSession = await _chatRepository.getOrCreateSingleChatSession();

      if (singleSession != null) {
        _messages = singleSession.messages.map((m) => m.copyWith(isOptimistic: false)).toList();
        _currentSessionId = singleSession.id;
        _logger.log('Single chat session loaded. ID: $_currentSessionId, Messages: ${_messages.length}');
      } else {
        _messages = [];
        _currentSessionId = null;
        _logger.log('No existing session found by backend, starting fresh chat state.');
      }
      _setState(ChatScreenState.loaded);

    } catch (e) {
      _logger.logError('Error loading/creating single chat session', e);
      _handleError("Failed to load your chat session. Please try again later.");
      _messages = [];
      _currentSessionId = null;
    }
  }

  Future<void> sendMessage(String userInput, {List<String>? symptoms}) async {
    if (_state == ChatScreenState.loadingAIResponse || userInput.trim().isEmpty) {
      _logger.log('Ignoring sendMessage: State is loadingAIResponse or input is empty.');
      return;
    }
    if (_authProvider.authStatus != AuthStatus.authenticated) {
      _logger.logError("Cannot send message: User not authenticated.");
      _handleError("Authentication error. Please log in again.");
      return;
    }
    final currentUserProfile = _userProfileProvider.profile;
    if (currentUserProfile == null) {
      _logger.logError("Cannot send message: User profile not loaded.");
      _handleError("User profile not available. Please wait or reload.");
      return;
    }

    if (_currentSessionId == null && _state == ChatScreenState.error) {
      _logger.logWarning("In error state with no Session ID, attempting session reload before sending.");
      await loadOrCreateSingleChatSession();
      if (_state == ChatScreenState.error || _currentSessionId == null) {
        _logger.logError("Session reload failed or still no ID. Cannot send message.");
        _handleError("Failed to establish chat session. Please try sending again.");
        return;
      }
    }

    final tempUserId = 'temp_user_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
    final userMessage = MessageModel(
        id: tempUserId,
        sender: Sender.user,
        content: userInput.trim(),
        timestamp: DateTime.now(),
        isOptimistic: true
    );

    _messages.add(userMessage);
    _setState(ChatScreenState.loadingAIResponse);
    _clearErrors();
    _logger.log('Added optimistic user message ($tempUserId). Calling API...');

    try {
      final profileMap = currentUserProfile.toJson();

      final result = await _chatRepository.sendMessage(
          userInput.trim(),
          _currentSessionId,
          symptoms,
          profileMap
      );

      _currentSessionId = result.sessionId;

      final aiMessage = MessageModel(
        id: result.aiMessageId,
        sender: Sender.ai,
        content: result.aiResponseDetails.responseText ?? result.aiResponseDetails.fullText ?? "[AI Response Error]",
        timestamp: DateTime.now(),
        aiResponseDetails: result.aiResponseDetails,
        isOptimistic: false,
      );

      List<MessageModel> newMessages = List.from(_messages);
      final userMessageIndex = newMessages.indexWhere((msg) => msg.id == tempUserId);
      if (userMessageIndex != -1) {
        newMessages.removeAt(userMessageIndex);
        _logger.log("Replaced optimistic message ($tempUserId) with confirmed AI response.");
      } else {
        _logger.logWarning("Optimistic message ($tempUserId) not found for removal after AI response.");
      }
      newMessages.add(aiMessage);
      _messages = newMessages;
      _setState(ChatScreenState.loaded);
      _logger.log('AI response received successfully. Session ID: $_currentSessionId');

    } catch (e) {
      _logger.logError('Error sending message or processing AI response', e);
      List<MessageModel> newMessages = List.from(_messages);
      newMessages.removeWhere((msg) => msg.id == tempUserId);
      _messages = newMessages;
      _logger.log("Removed optimistic message ($tempUserId) after API error.");
      _handleError('Failed to get AI response. Please check your connection and try again.');
    }
  }

  Future<bool> submitFeedback({
    required String messageId,
    required String thumbs,
    String? comment,
    String? reason,
  }) async {
    if (_currentSessionId == null) {
      _handleError("Cannot submit feedback: Chat session not active."); return false;
    }
    if (_authProvider.authStatus != AuthStatus.authenticated || _authProvider.user?.role != 'doctor') {
      _handleError("Feedback Error: Only doctors can submit feedback."); return false;
    }
    final messageIndex = _messages.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) {
      _handleError("Feedback Error: Original message not found."); return false;
    }
    final targetMessage = _messages[messageIndex];
    if (targetMessage.feedback != null) {
      _handleError("Feedback has already been submitted for this message."); return false;
    }
    if (targetMessage.sender != Sender.ai) {
      _handleError("Feedback Error: Can only provide feedback on AI responses."); return false;
    }

    _logger.log('Attempting to submit feedback for message $messageId...');
    final previousState = _state;

    try {
      await _feedbackRepository.submitFeedback(
          sessionId: _currentSessionId!,
          messageId: messageId,
          thumbs: thumbs,
          comment: comment,
          reason: reason
      );

      final feedbackData = FeedbackModel(
          doctorId: _authProvider.user!.id,
          thumbs: thumbs, comment: comment, reason: reason,
          timestamp: DateTime.now()
      );

      final updatedMessages = List<MessageModel>.from(_messages);
      updatedMessages[messageIndex] = targetMessage.copyWith(feedback: feedbackData);

      _messages = updatedMessages;

      _clearErrors();
      _setState(ChatScreenState.loaded);

      _logger.log('Feedback submitted and UI updated for message $messageId.');
      return true;

    } catch (e) {
      _logger.logError('Error submitting feedback', e);
      _handleError('Failed to submit feedback: ${e.toString().replaceFirst("Exception: ", "")}');
      _setState(ChatScreenState.error);
      return false;
    }
  }

  void clearDisplayedErrors() {
    _clearErrors();
  }
}
