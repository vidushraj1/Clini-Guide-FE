import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? text;
  final double size;
  final double strokeWidth;

  const LoadingIndicator({
    super.key,
    this.text,
    this.size = 36.0,
    this.strokeWidth = 3.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator.adaptive(
                strokeWidth: strokeWidth,
                backgroundColor: theme.disabledColor.withOpacity(0.2),
              ),
            ),
            if (text != null && text!.isNotEmpty) const SizedBox(height: 16),
            if (text != null && text!.isNotEmpty)
              Text(
                text!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.disabledColor),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}