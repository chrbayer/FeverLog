import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/reminder.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';

/// After a new reading: if it makes the next reminder unnecessary, asks
/// whether to skip it, or says so with a way back. Skipping is the default,
/// so a dismissed question skips too.
Future<void> offerToKeepReminder(
  BuildContext context,
  WidgetRef ref, {
  required int profileId,
  required DateTime reading,
  required DateTime? previous,
}) async {
  final l10n = context.l10n;
  final settings = ref.read(settingsRepositoryProvider);
  final config = (await settings.read()).reminderFor(profileId);
  if (!context.mounted) return;
  final now = DateTime.now();
  final skipped = config.skippedBy(reading, previous: previous, now: now);
  if (skipped == null) return;
  final when = DateUtils.isSameDay(skipped, now)
      ? l10n.timeText(skipped)
      : l10n.dateTimeText(skipped);
  Future<void> keep(ReminderConfig config) => settings.setReminder(
    profileId,
    config.copyWith(keepAtMs: () => skipped.millisecondsSinceEpoch),
  );

  if (!config.askSkip) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.reminderSkipped(when)),
        persist: false,
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: l10n.reminderKeep,
          onPressed: () => keep(config),
        ),
      ),
    );
    return;
  }

  final answer = await showDialog<({bool keep, bool ask})>(
    context: context,
    builder: (_) => _SkipDialog(when: when),
  );
  if (answer == null) return;
  final next = config.copyWith(askSkip: answer.ask);
  if (answer.keep) {
    await keep(next);
  } else if (!answer.ask) {
    await settings.setReminder(profileId, next);
  }
}

class _SkipDialog extends StatefulWidget {
  final String when;

  const _SkipDialog({required this.when});

  @override
  State<_SkipDialog> createState() => _SkipDialogState();
}

class _SkipDialogState extends State<_SkipDialog> {
  bool _ask = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void answer(bool keep) => Navigator.pop(context, (keep: keep, ask: _ask));
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.reminderSkipTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.reminderSkipBody(widget.when)),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.reminderSkipDontAsk),
            value: !_ask,
            onChanged: (value) => setState(() => _ask = !(value ?? false)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => answer(true),
          child: Text(l10n.reminderKeep),
        ),
        TextButton(
          onPressed: () => answer(false),
          child: Text(l10n.reminderSkip),
        ),
      ],
    );
  }
}
