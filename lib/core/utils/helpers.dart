import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  static String formatDateTime(DateTime dateTime) {
    try {
      return DateFormat('MMM d, yyyy hh:mm a').format(dateTime.toLocal());
    } catch (_) {
      return dateTime.toIso8601String();
    }
  }

  static String formatRelativeTime(DateTime dateTime) {
    try {
      final now = DateTime.now();
      final localDateTime = dateTime.toLocal();
      final difference = now.difference(localDateTime);

      if (difference.inSeconds < 5) {
        return 'Just now';
      } else if (difference.inSeconds < 60) {
        return '${difference.inSeconds}s ago';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24 && now.day == localDateTime.day) {
        return DateFormat('hh:mm a').format(localDateTime);
      } else if (difference.inDays == 1 || (difference.inHours < 48 && now.day != localDateTime.day)) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return DateFormat('EEEE').format(localDateTime);
      } else {
        return DateFormat.yMd().format(localDateTime);
      }
    } catch (_) {
      return DateFormat.yMd().format(dateTime.toLocal());
    }
  }

  static void showSnackBar(BuildContext context, String message, {bool isError = false, Duration duration = const Duration(seconds: 4)}) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Colors.green.shade700,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      ),
    );
  }

  static Future<bool?> showConfirmationDialog(BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDestructive = false,
  }) async {
    if (!context.mounted) return null;

    final theme = Theme.of(context);
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          title: Text(title),
          content: Text(content),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          actions: <Widget>[
            TextButton(
              child: Text(cancelText),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: isDestructive ? theme.colorScheme.error : theme.colorScheme.primary,
              ),
              child: Text(confirmText),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        );
      },
    );
  }
}