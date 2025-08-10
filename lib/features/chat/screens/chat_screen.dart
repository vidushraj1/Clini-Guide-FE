import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_field.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/error_message_widget.dart';
import '../../../core/utils/helpers.dart';

class ChatScreen extends StatefulWidget {
  final String? initialSessionId;

  const ChatScreen({super.key, this.initialSessionId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inputController = TextEditingController();
  ChatProvider? _chatProviderRef;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _chatProviderRef = Provider.of<ChatProvider>(context, listen: false);
      _chatProviderRef!.addListener(_maybeScrollToBottom);

    });
  }

  @override
  void dispose() {
    _chatProviderRef?.removeListener(_maybeScrollToBottom);
    _scrollController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _maybeScrollToBottom() {
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted || !_scrollController.hasClients) return;
      final scrollPosition = _scrollController.position;
      if (scrollPosition.maxScrollExtent > scrollPosition.minScrollExtent) {
        _scrollController.animateTo(
          scrollPosition.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final chatProvider = context.watch<ChatProvider>();
    final authProvider = context.watch<AuthProvider>();
    final bool isDoctor = authProvider.user?.role == 'doctor';
    final bool aiIsLoading = chatProvider.state == ChatScreenState.loadingAIResponse;

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: _buildMessageList(context, chatProvider, isDoctor),
          ),
        ),

        if (aiIsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: LoadingIndicator(text: 'AI is thinking...'),
          ),

        if (chatProvider.errorMessage != null && chatProvider.state == ChatScreenState.error)
          _buildErrorBanner(context, chatProvider.errorMessage!),

        ChatInputField(
          controller: _inputController,
          isLoading: aiIsLoading || chatProvider.state == ChatScreenState.loadingSession,
          onSend: (text) {
            context.read<ChatProvider>().sendMessage(text);
            _inputController.clear();
          },
        ),
      ],
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: theme.colorScheme.errorContainer.withOpacity(0.95),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: theme.colorScheme.onErrorContainer, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 18, color: theme.colorScheme.onErrorContainer),
            onPressed: () => context.read<ChatProvider>().clearDisplayedErrors(),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            tooltip: 'Dismiss Error',
          )
        ],
      ),
    );
  }

  Widget _buildMessageList(BuildContext context, ChatProvider chatProvider, bool isDoctor) {
    if (chatProvider.state == ChatScreenState.loadingSession && chatProvider.messages.isEmpty) {
      return const Center(child: LoadingIndicator(text: 'Loading Chat...'));
    }

    if (chatProvider.state == ChatScreenState.error && chatProvider.messages.isEmpty) {
      return Center(
        child: ErrorMessageWidget(
          message: chatProvider.errorMessage ?? 'Failed to load chat session',
          onRetry: () {
            context.read<ChatProvider>().loadOrCreateSingleChatSession();
          },
        ),
      );
    }

    if (chatProvider.messages.isEmpty &&
        chatProvider.state != ChatScreenState.loadingAIResponse &&
        chatProvider.state != ChatScreenState.loadingSession) {
      return Center(
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Text(
                'Describe your symptoms or ask a health question to start the conversation with CliniGuide.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                    fontSize: 16,
                    height: 1.4
                )
            ),
          )
      );
    }
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 8.0, left: 12.0, right: 12.0, top: 16.0),
        itemCount: chatProvider.messages.length,
        itemBuilder: (context, index) {
          final message = chatProvider.messages[index];
          final bool isConsecutive = index > 0 &&
              chatProvider.messages[index - 1].sender == message.sender;
          
          return Padding(
            key: ValueKey(message.id),
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: MessageBubble(
              message: message,
              isConsecutive: isConsecutive,
              isDoctor: isDoctor,
              onFeedback: (thumbsValue, commentValue, reasonValue) {
                context.read<ChatProvider>().submitFeedback(
                  messageId: message.id,
                  thumbs: thumbsValue,
                  comment: commentValue,
                  reason: reasonValue,
                ).then((success) {
                  if (!success && context.mounted) {
                    Helpers.showSnackBar(
                        context,
                        context.read<ChatProvider>().errorMessage ?? 'Failed to submit feedback',
                        isError: true
                    );
                  }
                });
              },
            ),
          );
        },
      ),
    );
  }
}