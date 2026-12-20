import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/repositories/backup_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';

class BackupActions {
  final BuildContext context;
  final WidgetRef ref;

  const BackupActions(this.context, this.ref);

  Future<void> export() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(backupRepositoryProvider);
    final settings = ref.read(settingsRepositoryProvider);
    try {
      final now = DateTime.now();
      final stamp = DateFormat('yyyy-MM-dd-HHmm', 'en').format(now);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/feverlog-$stamp.json');
      await file.writeAsString(await repository.export(), flush: true);
      final result = await SharePlus.instance.share(ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')]));
      if (result.status == ShareResultStatus.success) {
        await settings.setLastBackup(now);
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }

  Future<void> import() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(backupRepositoryProvider);
    final selection = ref.read(selectedProfileProvider.notifier);
    try {
      // No type filter: file managers label JSON too differently.
      final file = await openFile();
      if (file == null || !context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.backupImportTitle),
          content: Text(l10n.backupImportBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel)),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.replace)),
          ],
        ),
      );
      if (confirmed != true) return;

      final before = await repository.export();
      final count = await repository.import(await file.readAsString());
      selection.select(null);
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.backupImported(count)),
        persist: false,
        duration: const Duration(seconds: 15),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => repository.import(before),
        ),
      ));
    } on BackupFormatException catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(switch (e.error) {
        BackupError.notABackup => l10n.backupNotABackup,
        BackupError.tooNew => l10n.backupTooNew,
      })));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }
}
