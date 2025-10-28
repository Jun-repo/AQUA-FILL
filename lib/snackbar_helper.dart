import 'package:flutter/material.dart';

class SnackbarHelper {
  // Show floating SnackBar with customizable message, color, and duration
  static void showFloatingSnackBar(
    BuildContext context,
    String message, {
    Color backgroundColor = Colors.redAccent,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        duration: duration,
      ),
    );
  }
}
