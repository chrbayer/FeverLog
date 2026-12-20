import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup_crypto.dart';
import '../../data/repositories/backup_repository.dart';
import '../../l10n/l10n.dart';
import '../../platform/share_file.dart';
import '../../providers.dart';
import '../common/busy.dart';
import 'backup_dialogs.dart';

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
      final choice = await showBackupExportDialog(context);
      if (choice == null || !context.mounted) return;
      final now = DateTime.now();
      final text = await runBusy<String>(context, () async {
        final json = await repository.export();
        final password = choice.password;
        return password == null ? json : encryptBackup(json, password);
      });
      final stamp = DateFormat('yyyy-MM-dd-HHmm', 'en').format(now);
      final shared = await shareFile(
          'feverlog-$stamp.json', 'application/json', utf8.encode(text));
      if (shared) await settings.setLastBackup(now);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }

  /// The backup in the clear, or null if the user gave up on the password.
  Future<String?> _decrypt(String text) async {
    var wrong = false;
    while (context.mounted) {
      final password = await showBackupPasswordDialog(context, wrong: wrong);
      if (password == null || !context.mounted) return null;
      try {
        return await runBusy(context, () => decryptBackup(text, password));
      } on BackupFormatException catch (e) {
        if (e.error != BackupError.wrongPassword) rethrow;
        wrong = true;
      }
    }
    return null;
  }

  Future<void> import() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(backupRepositoryProvider);
    final selection = ref.read(selectedProfileProvider.notifier);
    try {
      // No type filter: file managers label JSON too differently.
      final file = await openFile();
      if (file == null) return;
      var text = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      if (isEncryptedBackup(text)) {
        final clear = await _decrypt(text);
        if (clear == null) return;
        text = clear;
      }
      if (!context.mounted) return;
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
      final count = await repository.import(text);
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
        BackupError.wrongPassword => l10n.backupWrongPassword,
      })));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }
}
