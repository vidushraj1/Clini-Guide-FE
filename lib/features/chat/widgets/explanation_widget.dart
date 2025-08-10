import 'package:flutter/material.dart';

class ExplanationWidget extends StatelessWidget {
  final Map<String, dynamic>? explanationData;

  const ExplanationWidget({super.key, this.explanationData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = explanationData?['status'] as String?;
    final data = explanationData?['data'];
    final message = explanationData?['message'] as String?;

    Widget content;
    if (status == 'success' && data is Map && data['tokens'] is List) {
      final List<dynamic> tokensData = data['tokens'];
      content = _buildSuccessContent(theme, tokensData);
    } else if (status == 'failed') {
      content = Text(
        'Failed to load explanation: ${message ?? 'Unknown error'}',
        style: TextStyle(color: theme.colorScheme.error, fontStyle: FontStyle.italic),
      );
    } else if (status == 'not_generated' || status == 'placeholder'){
      content = Text(
        message ?? 'Explanation not generated for this response.',
        style: TextStyle(color: theme.disabledColor, fontStyle: FontStyle.italic),
      );
    }
    else {
      return const SizedBox.shrink();
    }

    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        title: Text(
          'AI Reasoning Insight',
          style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.normal
          ),
        ),
        trailing: Icon(
          Icons.info_outline,
          size: 18,
          color: theme.colorScheme.secondary.withOpacity(0.7),
        ),
        initiallyExpanded: false,
        childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          content,
        ],
      ),
    );
  }

  Widget _buildSuccessContent(ThemeData theme, List<dynamic> tokensData) {
    if (tokensData.isEmpty) {
      return const Text('No token importance data available.', style: TextStyle(fontStyle: FontStyle.italic));
    }

    try {
      tokensData.sort((a, b) {
        final scoreA = (a is Map ? a['score'] as num? : 0.0) ?? 0.0;
        final scoreB = (b is Map ? b['score'] as num? : 0.0) ?? 0.0;
        return scoreB.abs().compareTo(scoreA.abs());
      });
    } catch (e) {
      print("Error sorting explanation tokens: $e");
    }


    const int topN = 10;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Most Influential Words/Tokens (Top $topN):',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6.0,
          runSpacing: 4.0,
          children: tokensData.take(topN).map((tokenInfo) {
            final String token = (tokenInfo is Map ? tokenInfo['token']?.toString() : '?') ?? '?';
            final double score = (tokenInfo is Map ? (tokenInfo['score'] as num?)?.toDouble() : 0.0) ?? 0.0;

            final colorIntensity = (score.abs() * 3).clamp(0.0, 1.0);

            final Color chipColor = score >= 0
                ? Colors.green.shade600
                : Colors.red.shade600;

            final Color backgroundColor = score >= 0
                ? Colors.green.shade50.withOpacity(colorIntensity * 0.8 + 0.1)
                : Colors.red.shade50.withOpacity(colorIntensity * 0.8 + 0.1);

            return Chip(
              label: Text(token),
              labelStyle: theme.textTheme.labelSmall?.copyWith(
                color: chipColor,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              backgroundColor: backgroundColor,
              side: BorderSide(color: chipColor.withOpacity(0.3)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              visualDensity: VisualDensity.compact,
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        Text(
          '(Color indicates positive/negative influence; Intensity indicates strength)',
          style: theme.textTheme.labelSmall?.copyWith(color: theme.disabledColor),
        )
      ],
    );
  }
}