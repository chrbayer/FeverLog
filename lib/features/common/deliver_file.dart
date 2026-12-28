import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../platform/save_document.dart';
import '../../platform/share_file.dart';

/// Asks whether to save [bytes] as a file or to share them with another app.
///
/// True only for a saved file that was read back and is complete. What
/// another app makes of a shared one stays unknown: Nextcloud once kept an
/// empty file. [isBackup] says so before the choice, as afterwards the other
/// app covers this one.
Future<bool> deliverFile(BuildContext context, String name, String mimeType,
    Uint8List bytes,
    {bool isBackup = false}) async {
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
            subtitle: isBackup ? Text(l10n.fileSaveHint) : null,
            onTap: () => Navigator.pop(context, true),
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: Text(l10n.fileShare),
            subtitle: isBackup ? Text(l10n.fileShareHint) : null,
            onTap: () => Navigator.pop(context, false),
          ),
        ],
      ),
    ),
  );
  if (save == null) return false;
  if (!save) {
    await shareFile(name, mimeType, bytes);
    return false;
  }
  final problem = await saveDocument(name, mimeType, bytes);
  if (problem == null) return false;
  final saved = problem.isEmpty;
  messenger.showSnackBar(SnackBar(
      content: Text(
          saved ? l10n.fileSaved : l10n.fileUnconfirmed(problem)),
      duration: const Duration(seconds: 8)));
  return saved;
}
