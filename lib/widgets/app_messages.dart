import 'package:flutter/material.dart';

/// Shows a short message at the bottom of the screen.
void showAppMessage(BuildContext context, String message,
    {bool isError = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
    ),
  );
}
