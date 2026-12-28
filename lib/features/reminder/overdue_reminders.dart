import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';

/// One card for each profile whose reading is overdue, whichever is shown: a
/// notification can come late, or be gone before anyone saw it.
class OverdueReminders extends ConsumerStatefulWidget {
  const OverdueReminders({super.key});

  @override
  ConsumerState<OverdueReminders> createState() => _OverdueRemindersState();
}

class _OverdueRemindersState extends ConsumerState<OverdueReminders> {
  late final Timer _ticker;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
        const Duration(seconds: 30), (_) => setState(() {}));
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _ticker.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  DateTime? _overdue(Profile profile, DateTime now) {
    final config =
        ref.watch(preferencesProvider).value?.reminderFor(profile.id);
    final measurements = ref.watch(measurementsProvider(profile.id)).value;
    // Not loaded yet is not the same as never measured.
    if (config == null || measurements == null) return null;
    final last = measurements.firstOrNull?.measuredAtMs;
    return config.overdue(
      lastMeasurement:
          last == null ? null : DateTime.fromMillisecondsSinceEpoch(last),
      now: now,
    );
  }

  Future<void> _dismiss(Profile profile, DateTime at) async {
    final settings = ref.read(settingsRepositoryProvider);
    final config = (await settings.read()).reminderFor(profile.id);
    await settings.setReminder(profile.id,
        config.copyWith(dismissedMs: at.millisecondsSinceEpoch));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    return Column(
      children: [
        for (final profile
            in ref.watch(profilesProvider).value ?? const <Profile>[])
          if (_overdue(profile, now) case final at?)
            Card(
              key: ValueKey(profile.id),
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              color: colors.secondaryContainer,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                textColor: colors.onSecondaryContainer,
                iconColor: colors.onSecondaryContainer,
                leading: const Icon(Icons.notification_important_outlined),
                title: Text(l10n.reminderOverdue(DateUtils.isSameDay(at, now)
                    ? l10n.timeText(at)
                    : l10n.dateTimeText(at))),
                subtitle: Text(profile.name),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.reminderDismiss,
                  onPressed: () => _dismiss(profile, at),
                ),
                onTap: () =>
                    ref.read(openedReminderProvider.notifier).open(profile.id),
              ),
            ),
      ],
    );
  }
}
