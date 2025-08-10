import 'package:flutter/material.dart';

class ChatInputField extends StatefulWidget {
  final bool isLoading;
  final Function(String) onSend;
  final TextEditingController? controller;

  const ChatInputField({
    super.key,
    required this.isLoading,
    required this.onSend,
    this.controller,
  });

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  late final TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _textController = widget.controller ?? TextEditingController();
    _canSend = _textController.text.trim().isNotEmpty;
    _textController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant ChatInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        _textController.removeListener(_onTextChanged);
      }
      _textController = widget.controller ?? TextEditingController();
      _canSend = _textController.text.trim().isNotEmpty;
      _textController.addListener(_onTextChanged);
    }
    if (widget.isLoading != oldWidget.isLoading) {
      _updateCanSendState();
    }
  }

  void _onTextChanged() {
    _updateCanSendState();
  }

  void _updateCanSendState() {
    if (mounted) {
      final newCanSend = _textController.text.trim().isNotEmpty && !widget.isLoading;
      if (_canSend != newCanSend) {
        setState(() {
          _canSend = newCanSend;
        });
      }
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    if (widget.controller == null) {
      _textController.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_canSend) {
      final textToSend = _textController.text.trim();
      widget.onSend(textToSend);
      _textController.clear();
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool canActuallySend = _canSend;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: theme.canvasColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -1),
            blurRadius: 3,
            color: theme.shadowColor.withOpacity(0.08),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                textCapitalization: TextCapitalization.sentences,
                autocorrect: true,
                enableSuggestions: true,
                minLines: 1,
                maxLines: 5,
                enabled: !widget.isLoading,
                style: TextStyle(color: widget.isLoading ? theme.disabledColor : null),
                decoration: InputDecoration(
                  hintText: 'Type your message or question...',
                  fillColor: theme.inputDecorationTheme.fillColor ?? theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25.0),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  isDense: true,
                ),
                onSubmitted: canActuallySend ? (_) => _sendMessage() : null,
                textInputAction: TextInputAction.send,
              ),
            ),
            const SizedBox(width: 8.0),

            SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                icon: widget.isLoading
                    ? SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.0, color: colorScheme.onPrimary),
                )
                    : Icon(Icons.send_rounded, color: colorScheme.onPrimary),
                style: IconButton.styleFrom(
                    backgroundColor: canActuallySend ? colorScheme.primary : theme.disabledColor.withOpacity(0.5),
                    shape: const CircleBorder(),
                    disabledBackgroundColor: theme.disabledColor.withOpacity(0.3)
                ),
                tooltip: 'Send Message',
                onPressed: canActuallySend ? _sendMessage : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}