import 'package:flutter/material.dart';
import '../../../data/models/message_model.dart';
import '../../../core/utils/helpers.dart';
import 'feedback_dialog.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isConsecutive;
  final bool isDoctor;
  final Function(String thumbs, String? comment, String? reason) onFeedback;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isConsecutive,
    required this.isDoctor,
    required this.onFeedback,
  });
  
  TextSpan _buildFormattedAiResponse(BuildContext context, AiResponseDetails details) {
    final theme = Theme.of(context);
    final boldStyle = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold) ?? const TextStyle(fontWeight: FontWeight.bold);
    final normalStyle = theme.textTheme.bodyMedium ?? const TextStyle();
    final italicDisabledStyle = normalStyle.copyWith(fontStyle: FontStyle.italic, color: theme.disabledColor);
    final disclaimerTitleStyle = boldStyle.copyWith(fontStyle: FontStyle.italic);

    final List<InlineSpan> sections = [];

    TextSpan? createSectionSpan(String title, String? content, {TextStyle? titleStyle, TextStyle? contentStyle}) {
      final trimmedContent = content?.trim();
      if (trimmedContent == null || trimmedContent.isEmpty) {
        return null;
      }
      final formattedTitle = title.endsWith(':') ? '$title ' : '$title: ';
      return TextSpan(
          children: [
            TextSpan(text: formattedTitle, style: titleStyle ?? boldStyle),
            TextSpan(text: trimmedContent, style: contentStyle ?? normalStyle),
          ]
      );
    }

    final reasoningSpan = createSectionSpan("Reasoning", details.reasoning);
    final severitySpan = createSectionSpan("Severity Assessment", details.severityAssessment);
    final diagnosisSpan = createSectionSpan("Possible Condition", details.diagnosis);
    final suggestionSpan = createSectionSpan("Suggestion", details.medicationSuggestion);
    final nextQuestionSpan = createSectionSpan("Next Question", details.nextQuestion);

    if (reasoningSpan != null) sections.add(reasoningSpan);
    if (severitySpan != null) sections.add(severitySpan);
    if (diagnosisSpan != null) sections.add(diagnosisSpan);
    if (suggestionSpan != null) sections.add(suggestionSpan);
    if (nextQuestionSpan != null) sections.add(nextQuestionSpan);

    const String disclaimerTitle = "Disclaimer";
    const String disclaimerBody = "I am an AI assistant. This is not medical advice. Please consult a healthcare professional for diagnosis and treatment.";
    bool suggestionOrDiagnosisMade = (suggestionSpan != null) || (diagnosisSpan != null);

    TextSpan? disclaimerSpan;
    if (suggestionOrDiagnosisMade) {
      disclaimerSpan = createSectionSpan(
          disclaimerTitle,
          disclaimerBody,
          titleStyle: disclaimerTitleStyle,
          contentStyle: italicDisabledStyle
      );
      if (disclaimerSpan != null) sections.add(disclaimerSpan);
    }
    if (sections.isEmpty) {
      final fallbackText = details.fullText;
      if (fallbackText != null && fallbackText.trim().isNotEmpty) {
        sections.add(TextSpan(text: fallbackText.trim(), style: normalStyle));
        bool checkFallbackForDisclaimer = (fallbackText.toLowerCase().contains("suggestion:") ||
            fallbackText.toLowerCase().contains("condition:") ||
            fallbackText.toLowerCase().contains("diagnosis:")) &&
            !fallbackText.toLowerCase().contains("disclaimer:");
        if (checkFallbackForDisclaimer) {
          TextSpan? fallbackDisclaimerSpan = createSectionSpan(disclaimerTitle, disclaimerBody, titleStyle: disclaimerTitleStyle, contentStyle: italicDisabledStyle);
          if(fallbackDisclaimerSpan != null) {
            if(sections.isNotEmpty) sections.add(const TextSpan(text: '\n\n'));
            sections.add(fallbackDisclaimerSpan);
          }
        }
      } else {
        sections.add(TextSpan(text: '[AI response content unavailable]', style: italicDisabledStyle));
      }
    }

    List<InlineSpan> finalSpans = [];
    for (int i = 0; i < sections.length; i++) {
      finalSpans.add(sections[i]);
      if (i < sections.length - 1) {
        finalSpans.add(const TextSpan(text: '\n\n'));
      }
    }

    final aiTextColor = Theme.of(context).colorScheme.onSurface;
    final baseStyle = normalStyle.copyWith(color: aiTextColor, height: 1.4);
    return TextSpan(children: finalSpans, style: baseStyle);
  }


  @override
  Widget build(BuildContext context) {
    final bool isUser = message.sender == Sender.user;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bubbleColor = isUser ? colorScheme.primaryContainer : theme.cardColor;
    final textColor = isUser ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    final alignment = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    const double radiusValue = 18.0;
    final BorderRadius borderRadius = BorderRadius.only(
      topLeft: isUser ? const Radius.circular(radiusValue) : Radius.zero,
      topRight: !isUser ? const Radius.circular(radiusValue) : Radius.zero,
      bottomLeft: const Radius.circular(radiusValue),
      bottomRight: const Radius.circular(radiusValue),
    );
    final BorderRadius consecutiveRadius = BorderRadius.circular(radiusValue);
    final BorderRadius finalRadius = isConsecutive ? consecutiveRadius : borderRadius;

    final EdgeInsets margin = EdgeInsets.only(
      top: isConsecutive ? 3 : 10, bottom: 2,
      left: isUser ? 60 : 10, right: !isUser ? 60 : 10,
    );

    return Container(
      margin: margin,
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Material(
            borderRadius: finalRadius,
            color: bubbleColor,
            elevation: 0.5,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              child: SelectableText.rich(
                message.sender == Sender.ai && message.aiResponseDetails != null
                    ? _buildFormattedAiResponse(context, message.aiResponseDetails!)
                    : TextSpan(
                    text: message.content,
                    style: theme.textTheme.bodyMedium?.copyWith(color: textColor, height: 1.4)
                ),
                textAlign: TextAlign.start,
                contextMenuBuilder: (context, editableTextState) {
                  return AdaptiveTextSelectionToolbar.buttonItems(
                    anchors: editableTextState.contextMenuAnchors,
                    buttonItems: editableTextState.contextMenuButtonItems,
                  );
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 5.0, left: 8, right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                Text(
                  Helpers.formatRelativeTime(message.timestamp),
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.disabledColor),
                ),

                if (message.sender == Sender.ai && isDoctor) ...[
                  const SizedBox(width: 8),
                  _buildFeedbackSection(context, message),
                ],

                if (message.isOptimistic) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.access_time_rounded, size: 12, color: theme.disabledColor)
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection(BuildContext context, MessageModel aiMessage) {
    final theme = Theme.of(context);
    if (aiMessage.feedback != null) {
      return _buildFeedbackDisplay(theme, aiMessage.feedback!);
    } else {
      return _buildFeedbackButton(context, theme, aiMessage.id);
    }
  }

  Widget _buildFeedbackDisplay(ThemeData theme, FeedbackModel feedback) {
    final bool isThumbsUp = feedback.thumbs == 'up';
    final iconColor = isThumbsUp ? Colors.green.shade700 : Colors.red.shade700;
    final icon = isThumbsUp ? Icons.thumb_up_alt : Icons.thumb_down_alt;
    String tooltipMessage = isThumbsUp ? 'Rated helpful' : 'Rated unhelpful';
    if (feedback.reason?.isNotEmpty ?? false) { tooltipMessage += ' (Reason: ${feedback.reason})'; }
    if (feedback.comment?.isNotEmpty ?? false) { tooltipMessage += '\nComment: ${feedback.comment}'; }
    return Tooltip( message: tooltipMessage, preferBelow: false, child: Row( mainAxisSize: MainAxisSize.min, children: [ Icon(icon, size: 14, color: iconColor), const SizedBox(width: 4), Text( 'Feedback Submitted', style: theme.textTheme.labelSmall?.copyWith( color: theme.disabledColor, fontStyle: FontStyle.italic, ), ), ], ), );
  }

  Widget _buildFeedbackButton(BuildContext context, ThemeData theme, String messageId) {
    return Material( color: Colors.transparent, child: InkWell( onTap: () => _showFeedbackDialog(context, messageId), borderRadius: BorderRadius.circular(4), child: Padding( padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0), child: Row( mainAxisSize: MainAxisSize.min, children: [ Icon( Icons.feedback_outlined, size: 14, color: theme.colorScheme.secondary, ), const SizedBox(width: 4), Text( 'Rate Response', style: theme.textTheme.labelSmall?.copyWith( color: theme.colorScheme.secondary ), ), ], ), ), ), );
  }

  void _showFeedbackDialog(BuildContext context, String messageId) {
    showDialog( context: context, builder: (dialogContext) => FeedbackDialog( onSubmit: (thumbs, comment, reason) { onFeedback(thumbs, comment, reason); }, ), );
  }
}