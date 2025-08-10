import 'package:flutter/material.dart';

class FeedbackDialog extends StatefulWidget {
  final Function(String thumbs, String? comment, String? reason) onSubmit;

  const FeedbackDialog({super.key, required this.onSubmit});

  @override
  State<FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<FeedbackDialog> {
  String? _selectedThumbs;
  final _commentController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedThumbs != null) {
      widget.onSubmit(
        _selectedThumbs!,
        _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
        _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
      );
      if(mounted) Navigator.of(context).pop();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please select thumbs up or down to submit feedback.'),
            backgroundColor: Colors.orangeAccent,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Submit Response Feedback'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Rate this AI response:', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildThumbButton(
                  context: context,
                  value: 'up',
                  icon: Icons.thumb_up_alt_outlined,
                  selectedIcon: Icons.thumb_up_alt,
                  tooltip: 'Helpful / Correct',
                ),
                _buildThumbButton(
                  context: context,
                  value: 'down',
                  icon: Icons.thumb_down_alt_outlined,
                  selectedIcon: Icons.thumb_down_alt,
                  tooltip: 'Unhelpful / Incorrect',
                ),
              ],
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _commentController,
              decoration: InputDecoration(
                labelText: 'Add a comment (Optional)',
                hintText: 'Explain why you chose this rating...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: 'Reason Category (Optional)',
                hintText: 'e.g., Incomplete, Unsafe, Off-topic...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 1,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            if(mounted) Navigator.of(context).pop();
          },
        ),
        ElevatedButton(
          onPressed: _selectedThumbs != null ? _submit : null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          child: const Text('Submit Feedback'),
        ),
      ],
    );
  }

  Widget _buildThumbButton({
    required BuildContext context,
    required String value,
    required IconData icon,
    required IconData selectedIcon,
    required String tooltip,
  }) {
    final bool isSelected = _selectedThumbs == value;
    final color = value == 'up' ? Colors.green.shade600 : Colors.red.shade600;
    final selectedBorderColor = value == 'up' ? Colors.green.shade700 : Colors.red.shade700;
    final unselectedColor = Theme.of(context).disabledColor;
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => setState(() => _selectedThumbs = value),
        borderRadius: BorderRadius.circular(50),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? color.withOpacity(0.1) : theme.colorScheme.surface.withOpacity(0.5),
              border: Border.all(
                color: isSelected ? selectedBorderColor : unselectedColor.withOpacity(0.5),
                width: isSelected ? 2.0 : 1.5,
              )
          ),
          child: Icon(
            isSelected ? selectedIcon : icon,
            color: isSelected ? color : unselectedColor,
            size: 30, // Icon size
          ),
        ),
      ),
    );
  }
}