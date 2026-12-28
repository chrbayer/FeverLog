import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../platform/save_document.dart';
import '../../platform/share_file.dart';

/// Asks whether to save [bytes] as a file or to share them with another app;
/// true if either was done.
Future<bool> deliverFile(BuildContext context, String name, String mimeType,
    Uint8List bytes) async {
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
  if (!save) return shareFile(name, mimeType, bytes);
  final saved = await saveDocument(name, mimeType, bytes);
  if (saved) messenger.showSnackBar(SnackBar(content: Text(l10n.fileSaved)));
  return saved;
}
