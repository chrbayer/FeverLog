import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/preferences.dart';
import '../../domain/reminder.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../profiles/profile_header.dart';

/// Every change applies at once, as in the settings.
class ReminderScreen extends ConsumerStatefulWidget {
  final Profile profile;

  const ReminderScreen({super.key, required this.profile});

  @override
  ConsumerState<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends ConsumerState<ReminderScreen> {
  /// Null until known.
  bool? _allowed;
  bool _exact = true;
  bool _xiaomi = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final scheduler = ref.read(reminderSchedulerProvider);
    if (scheduler == null) return;
    final allowed = await scheduler.isAllowed();
    final exact = await scheduler.isExact();
    final xiaomi = await scheduler.isXiaomi();
    if (!mounted) return;
    setState(() {
      _allowed = allowed;
      _exact = exact;
      _xiaomi = xiaomi;
    });
  }

  Future<void> _requestPermission() async {
    final allowed = await ref
        .read(reminderSchedulerProvider)
        ?.requestPermission();
    if (mounted) setState(() => _allowed = allowed);
  }

  Future<void> _requestExact() async {
    final exact = await ref.read(reminderSchedulerProvider)?.requestExact();
    if (mounted) setState(() => _exact = exact ?? false);
  }

  void _save(ReminderConfig config) {
    final before = ref
        .read(preferencesProvider)
        .value
        ?.reminderFor(widget.profile.id);
    ref
        .read(settingsRepositoryProvider)
        .setReminder(
          widget.profile.id,
          before != null && config.sameTimes(before)
              ? config
              : config.copyWith(
                  changedAtMs: DateTime.now().millisecondsSinceEpoch,
                ),
        );
  }

  Future<int?> _pickTime(int initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = (ref.watch(preferencesProvider).value ?? const Preferences())
        .reminderFor(widget.profile.id);
    final last = ref
        .watch(measurementsProvider(widget.profile.id))
        .value
        ?.firstOrNull
        ?.measuredAtMs;
    final next = config
        .plan(
          lastMeasurement: last == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(last),
          now: DateTime.now(),
        )
        .firstOrNull;

    void select(ReminderMode? mode) {
      if (mode == null) return;
      _save(config.copyWith(mode: mode));
      if (mode != ReminderMode.off && _allowed != true) _requestPermission();
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reminder)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ProfileHeader(widget.profile),
            ),
            RadioGroup<ReminderMode>(
              groupValue: config.mode,
              onChanged: select,
              child: Column(
                children: [
                  RadioListTile(
                    value: ReminderMode.off,
                    title: Text(l10n.reminderOff),
                  ),
                  RadioListTile(
                    value: ReminderMode.interval,
                    title: Text(l10n.reminderInterval),
                    subtitle: Text(l10n.reminderIntervalHint),
                  ),
                  RadioListTile(
                    value: ReminderMode.fixedTimes,
                    title: Text(l10n.reminderFixed),
                    subtitle: Text(l10n.reminderFixedHint),
                  ),
                ],
              ),
            ),
            const Divider(),
            if (config.mode == ReminderMode.interval) ..._interval(config),
            if (config.mode == ReminderMode.fixedTimes) _fixed(config),
            if (config.mode != ReminderMode.off) ..._repeat(config),
            if (config.mode != ReminderMode.off)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      next == null
                          ? l10n.reminderNextNone
                          : l10n.reminderNext(l10n.dateTimeText(next.at)),
                      style: theme.textTheme.titleSmall,
                    ),
                    if (!_exact) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.reminderInexact,
                        style: theme.textTheme.bodySmall,
                      ),
                      TextButton(
                        onPressed: _requestExact,
                        child: Text(l10n.reminderExact),
                      ),
                    ],
                    if (_allowed == false) ...[
                      const SizedBox(height: 16),
                      Text(
                        l10n.reminderNotAllowed,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      TextButton(
                        onPressed: _requestPermission,
                        child: Text(l10n.reminderAllow),
                      ),
                    ],
                  ],
                ),
              ),
            if (config.mode != ReminderMode.off && _xiaomi)
              XiaomiHint(
                onAutostart: () =>
                    ref.read(reminderSchedulerProvider)?.openAutostart(),
                onAppSettings: () =>
                    ref.read(reminderSchedulerProvider)?.openAppSettings(),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _interval(ReminderConfig config) {
    final l10n = context.l10n;
    final hours = config.intervalHours;
    return [
      ListTile(
        title: Text(l10n.reminderHours(hours)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              tooltip: l10n.reminderShorter,
              onPressed: hours <= 1
                  ? null
                  : () => _save(config.copyWith(intervalHours: hours - 1)),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: l10n.reminderLonger,
              onPressed: hours >= ReminderConfig.maxIntervalHours
                  ? null
                  : () => _save(config.copyWith(intervalHours: hours + 1)),
            ),
          ],
        ),
      ),
      SwitchListTile(
        title: Text(l10n.reminderQuiet),
        subtitle: Text(l10n.reminderQuietHint),
        value: config.quiet,
        onChanged: (value) => _save(config.copyWith(quiet: value)),
      ),
      if (config.quiet)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: Text(
                  l10n.reminderFrom(l10n.minuteText(config.quietFrom)),
                ),
                onPressed: () async {
                  final minute = await _pickTime(config.quietFrom);
                  if (minute != null) _save(config.copyWith(quietFrom: minute));
                },
              ),
              ActionChip(
                label: Text(l10n.reminderTo(l10n.minuteText(config.quietTo))),
                onPressed: () async {
                  final minute = await _pickTime(config.quietTo);
                  if (minute != null) _save(config.copyWith(quietTo: minute));
                },
              ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _repeat(ReminderConfig config) {
    final l10n = context.l10n;
    const choices = ReminderConfig.repeatChoices;
    final minutes = config.repeatMinutes;
    final index = choices.indexOf(minutes);
    void choose(int i) => _save(config.copyWith(repeatMinutes: choices[i]));
    return [
      SwitchListTile(
        title: Text(l10n.reminderRepeat),
        subtitle: Text(
          l10n.reminderRepeatHint(ReminderConfig.repeatFor.inHours),
        ),
        value: minutes > 0,
        onChanged: (on) => _save(config.copyWith(repeatMinutes: on ? 10 : 0)),
      ),
      if (minutes > 0)
        ListTile(
          title: Text(l10n.reminderRepeatEvery(minutes)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                tooltip: l10n.reminderShorter,
                onPressed: index <= 0 ? null : () => choose(index - 1),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: l10n.reminderLonger,
                onPressed: index >= choices.length - 1
                    ? null
                    : () => choose(index + 1),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _fixed(ReminderConfig config) {
    final l10n = context.l10n;
    void saveTimes(Iterable<int> times) =>
        _save(config.copyWith(times: times.toSet().toList()..sort()));
    final skip = config.skipHours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            children: [
              for (final time in config.times)
                InputChip(
                  label: Text(l10n.minuteText(time)),
                  deleteButtonTooltipMessage: l10n.remove,
                  onDeleted: () =>
                      saveTimes(config.times.where((t) => t != time)),
                  onPressed: () async {
                    final minute = await _pickTime(time);
                    if (minute == null) return;
                    saveTimes([
                      for (final t in config.times) t == time ? minute : t,
                    ]);
                  },
                ),
              if (config.times.length < ReminderConfig.maxTimes)
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: Text(l10n.reminderAddTime),
                  onPressed: () async {
                    final minute = await _pickTime(12 * 60);
                    if (minute != null) saveTimes([...config.times, minute]);
                  },
                ),
            ],
          ),
        ),
        ListTile(
          title: Text(l10n.reminderSkipHours(skip)),
          subtitle: Text(l10n.reminderSkipHoursHint),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                tooltip: l10n.reminderShorter,
                onPressed: skip <= 0
                    ? null
                    : () => _save(config.copyWith(skipHours: skip - 1)),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: l10n.reminderLonger,
                onPressed: skip >= ReminderConfig.maxSkipHours
                    ? null
                    : () => _save(config.copyWith(skipHours: skip + 1)),
              ),
            ],
          ),
        ),
        if (skip > 0)
          SwitchListTile(
            title: Text(l10n.reminderSkipAsk),
            subtitle: Text(
              config.askSkip ? l10n.reminderSkipAskOn : l10n.reminderSkipAskOff,
            ),
            value: config.askSkip,
            onChanged: (value) => _save(config.copyWith(askSkip: value)),
          ),
      ],
    );
  }
}

class XiaomiHint extends StatelessWidget {
  final VoidCallback onAutostart;
  final VoidCallback onAppSettings;

  const XiaomiHint({
    super.key,
    required this.onAutostart,
    required this.onAppSettings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.xiaomiTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(l10n.xiaomiBody),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: onAutostart,
                  child: Text(l10n.xiaomiAutostart),
                ),
                OutlinedButton(
                  onPressed: onAppSettings,
                  child: Text(l10n.xiaomiBattery),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
