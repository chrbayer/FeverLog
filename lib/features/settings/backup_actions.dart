import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup_crypto.dart';
import '../../data/repositories/backup_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/reminder.dart';
import '../../l10n/l10n.dart';
import '../../platform/open_document.dart';
import '../../platform/reminder_scheduler.dart';
import '../../providers.dart';
import '../common/busy.dart';
import '../common/deliver_file.dart';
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
      if (!context.mounted) return;
      final done = await deliverFile(context, 'feverlog-$stamp.json',
          'application/json', utf8.encode(text),
          isBackup: true);
      if (done) await settings.setLastBackup(now);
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

  /// Replaces everything with a backup of the user's choice. On the first
  /// start there is nothing to replace, so it does not ask.
  Future<void> import(
      {bool firstRun = false,
      Future<Uint8List?> Function() open = openDocument}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(backupRepositoryProvider);
    final selection = ref.read(selectedProfileProvider.notifier);
    // Read now: on the first start this screen is gone after the import.
    final settings = ref.read(settingsRepositoryProvider);
    final scheduler = ref.read(reminderSchedulerProvider);
    try {
      final bytes = await open();
      if (bytes == null) return;
      if (bytes.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupEmpty)));
        return;
      }
      var text = utf8.decode(bytes, allowMalformed: true);
      if (isEncryptedBackup(text)) {
        final clear = await _decrypt(text);
        if (clear == null) return;
        text = clear;
      }
      repository.check(text);
      if (!context.mounted) return;
      final confirmed = firstRun || await showDialog<bool>(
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
      ) == true;
      if (!confirmed) return;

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
      // Not awaited: whatever becomes of it, the data has been restored.
      unawaited(_allowReminders(settings, scheduler));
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

  /// A restored reminder is on, but a new phone has not allowed it yet.
  static Future<void> _allowReminders(
      SettingsRepository settings, ReminderScheduler? scheduler) async {
    if (scheduler == null) return;
    final reminders = (await settings.read()).reminders.values;
    if (reminders.every((r) => r.mode == ReminderMode.off)) return;
    if (!await scheduler.isAllowed()) await scheduler.requestPermission();
  }
}
