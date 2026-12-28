import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../platform/save_document.dart';
import '../../platform/share_file.dart';

/// Asks whether to save [bytes] as a file or to share them with another app.
///
/// True only for a saved file that was read back and is complete. What
/// another app makes of a shared one stays unknown: Nextcloud once kept an
/// empty file. With [warnWhenShared] the user is told to look for themselves.
Future<bool> deliverFile(BuildContext context, String name, String mimeType,
    Uint8List bytes,
    {bool warnWhenShared = false}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final save = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.save_alt),
            title: Text(l10n.fileSave),
            onTap: () => Navigator.pop(context, true),
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: Text(l10n.fileShare),
            onTap: () => Navigator.pop(context, false),
          ),
        ],
      ),
    ),
  );
  if (save == null) return false;
  void say(String text) => messenger.showSnackBar(SnackBar(
      content: Text(text), duration: const Duration(seconds: 8)));
  if (!save) {
    final shared = await shareFile(name, mimeType, bytes);
    if (shared && warnWhenShared) say(l10n.fileSharedUnchecked);
    return false;
  }
  final saved = await saveDocument(name, mimeType, bytes);
  if (saved == null) return false;
  say(saved ? l10n.fileSaved : l10n.fileUnconfirmed);
  return saved;
}
