import 'package:material_ui/material_ui.dart';

/// Deleting asks nothing and offers this instead.
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) =>
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      persist: false,
      duration: const Duration(seconds: 10),
      action: SnackBarAction(label: undoLabel, onPressed: onUndo),
    ));
