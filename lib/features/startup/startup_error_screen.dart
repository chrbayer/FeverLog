import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/db/open_database.dart';
import '../../l10n/l10n.dart';

/// Shown instead of the app when the database does not open. It must never
/// offer to start over: the measurements are still in that file.
class StartupErrorScreen extends StatelessWidget {
  final Object error;

  const StartupErrorScreen({super.key, required this.error});

  Future<void> _share(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.backupFailed;
    try {
      final file = await databaseFile();
      // The database, its WAL, and any copy made before a migration.
      final files = [
        for (final entry in file.parent.listSync())
          if (entry is File && entry.path.startsWith(file.path))
            XFile(entry.path, mimeType: 'application/octet-stream'),
      ];
      await SharePlus.instance.share(ShareParams(files: files));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.startupErrorTitle, style: text.headlineSmall),
            const SizedBox(height: 16),
            Text(l10n.startupErrorBody),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _share(context),
              child: Text(l10n.startupErrorShare),
            ),
            const SizedBox(height: 24),
            SelectableText('$error', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
