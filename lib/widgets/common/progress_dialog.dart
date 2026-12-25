import 'package:flutter/material.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';

/// Shows a blocking "Working…" dialog while [task] runs.
/// Returns the result, or null when it failed (a message is shown).
Future<T?> runWithProgress<T>(
  BuildContext context,
  String label,
  Future<T> Function() task, {
  String failure = 'Something went wrong',
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 20),
            Expanded(child: Text(label, style: AppTheme.itemTitle)),
          ],
        ),
      ),
    ),
  );
  try {
    return await task();
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(failure)));
    return null;
  } finally {
    navigator.pop();
  }
}
