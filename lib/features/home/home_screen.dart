import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/preferences.dart';
import '../../domain/reminder.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../analysis/analysis_tab.dart';
import '../episodes/episode_editor_screen.dart';
import '../episodes/episode_period.dart';
import '../episodes/episodes_tab.dart';
import '../measurement/measurement_editor_screen.dart';
import '../measurement/measurement_tile.dart';
import '../medication/medication_editor_screen.dart';
import '../medication/medication_tile.dart';
import '../profiles/profile_avatar.dart';
import '../profiles/profile_editor_screen.dart';
import '../profiles/profile_sheet.dart';
import '../reminder/overdue_reminders.dart';
import '../reminder/reminder_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final preferences = ref.watch(preferencesProvider);
    if (profiles.hasError || preferences.hasError) {
      return Scaffold(body: Center(child: Text(context.l10n.loadError)));
    }
    if (!profiles.hasValue || !preferences.hasValue) return const Scaffold();

    final active = ref.watch(activeProfileProvider);
    if (active == null) return const ProfileEditorScreen(firstRun: true);
    void openReminder() =>
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) _openReminder(context, ref);
        });
    // A covered screen is not rebuilt, so a tap while the app runs needs a
    // listener; one before the first build is still waiting here.
    ref.listen(openedReminderProvider, (_, id) {
      if (id != null) openReminder();
    });
    if (ref.read(openedReminderProvider) != null) openReminder();
    return _ProfileHome(profile: active, preferences: preferences.value!);
  }

  /// A tapped reminder leads straight to a new reading for its profile.
  Future<void> _openReminder(BuildContext context, WidgetRef ref) async {
    final id = ref.read(openedReminderProvider);
    if (id == null) return;
    final opened = ref.read(openedReminderProvider.notifier);
    opened.clear();
    final profile = ref
        .read(profilesProvider)
        .value
        ?.where((p) => p.id == id)
        .firstOrNull;
    // Tapped again while measuring: the open editor is the one wanted.
    if (profile == null ||
        opened.busy ||
        MeasurementEditorScreen.openForNew > 0) {
      return;
    }
    ref.read(selectedProfileProvider.notifier).select(id);
    ref.read(selectedTabProvider.notifier).select(HomeTab.log);
    final unit = ref.read(preferencesProvider).value!.unit;
    opened.busy = true;
    try {
      final measurements = await ref.read(measurementsProvider(id).future);
      if (!context.mounted || MeasurementEditorScreen.openForNew > 0) return;
      await Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => MeasurementEditorScreen(
                    profile: profile,
                    unit: unit,
                    previous: measurements.firstOrNull,
                  )));
    } finally {
      opened.busy = false;
    }
  }
}

class _ProfileHome extends ConsumerWidget {
  final Profile profile;
  final Preferences preferences;

  const _ProfileHome({required this.profile, required this.preferences});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tab = ref.watch(selectedTabProvider);
    final measurementsValue = ref.watch(measurementsProvider(profile.id));
    final medicationsValue = ref.watch(medicationsProvider(profile.id));
    final episodesValue = ref.watch(episodesProvider(profile.id));
    final measurements = measurementsValue.value;
    final medications = medicationsValue.value;
    final episodes = episodesValue.value;
    final failed = measurementsValue.hasError ||
        medicationsValue.hasError ||
        episodesValue.hasError;
    final loaded =
        measurements != null && medications != null && episodes != null;

    void push(Widget screen) => Navigator.push(
        context, MaterialPageRoute<void>(builder: (_) => screen));

    void editMeasurement([Measurement? measurement]) =>
        push(MeasurementEditorScreen(
          profile: profile,
          unit: preferences.unit,
          measurement: measurement,
          previous: measurements?.firstOrNull,
        ));

    void editMedication([Medication? medication]) =>
        push(MedicationEditorScreen(
          profile: profile,
          medication: medication,
          previous: medications ?? const [],
        ));

    void editEpisode([Episode? episode]) => push(EpisodeEditorScreen(
          profile: profile,
          episode: episode,
          existing: episodes ?? const [],
        ));

    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => showProfileSheet(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ProfileAvatar(profile, radius: 16),
              const SizedBox(width: 8),
              Flexible(
                child: Text(profile.name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
                preferences.reminderFor(profile.id).mode == ReminderMode.off
                    ? Icons.notifications_none
                    : Icons.notifications_active),
            tooltip: l10n.reminder,
            onPressed: () => push(ReminderScreen(profile: profile)),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => push(const SettingsScreen()),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (i) =>
            ref.read(selectedTabProvider.notifier).select(HomeTab.values[i]),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.list), label: l10n.tabLog),
          NavigationDestination(
              icon: const Icon(Icons.show_chart), label: l10n.tabAnalysis),
          NavigationDestination(
              icon: const Icon(Icons.sick_outlined), label: l10n.tabEpisodes),
        ],
      ),
      floatingActionButton: !loaded
          ? null
          : switch (tab) {
              HomeTab.log => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton(
                      heroTag: 'medication',
                      onPressed: editMedication,
                      tooltip: l10n.addMedication,
                      child: const Icon(Icons.medication_outlined),
                    ),
                    const SizedBox(width: 12),
                    FloatingActionButton.extended(
                      heroTag: 'measurement',
                      onPressed: editMeasurement,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addMeasurement),
                    ),
                  ],
                ),
              HomeTab.analysis => null,
              HomeTab.episodes => FloatingActionButton.extended(
                  heroTag: 'episode',
                  onPressed: editEpisode,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addEpisode),
                ),
            },
      body: failed
          ? Center(child: Text(l10n.loadError))
          : !loaded
              ? const SizedBox()
              : switch (tab) {
                  HomeTab.log => _Log(
                      measurements: measurements,
                      medications: medications,
                      running: episodes
                          .where((e) => e.endedAtMs == null)
                          .firstOrNull,
                      preferences: preferences,
                      onMeasurement: editMeasurement,
                      onMedication: editMedication,
                    ),
                  HomeTab.analysis => AnalysisTab(
                      profile: profile,
                      measurements: measurements,
                      medications: medications,
                      episodes: episodes,
                      preferences: preferences,
                      onEditMeasurement: editMeasurement,
                      onEditMedication: editMedication,
                    ),
                  HomeTab.episodes => EpisodesTab(
                      episodes: episodes,
                      measurements: measurements,
                      preferences: preferences,
                      onEdit: editEpisode,
                    ),
                },
    );
  }
}

/// Measurements and medications in one timeline, newest first.
class _Log extends StatelessWidget {
  final List<Measurement> measurements;
  final List<Medication> medications;
  final Episode? running;
  final Preferences preferences;
  final void Function(Measurement) onMeasurement;
  final void Function(Medication) onMedication;

  const _Log({
    required this.measurements,
    required this.medications,
    required this.running,
    required this.preferences,
    required this.onMeasurement,
    required this.onMedication,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final entries = [
      for (final m in measurements)
        (
          ms: m.measuredAtMs,
          tile: MeasurementTile(
              row: m, preferences: preferences, onTap: onMeasurement) as Widget
        ),
      for (final m in medications)
        (ms: m.takenAtMs, tile: MedicationTile(m, onTap: onMedication)),
    ]..sort((a, b) => b.ms.compareTo(a.ms));
    String day(int i) => l10n.dayText(
        DateTime.fromMillisecondsSinceEpoch(entries[i].ms), now);

    final header = [
      const OverdueReminders(),
      if (running case final episode?)
        ListTile(
          leading: const Icon(Icons.sick_outlined),
          title: Text(episode.name),
          subtitle: Text(l10n.spanText(episode.startedAt, null)),
        ),
      if (measurements.isNotEmpty)
        _LatestCard(latest: measurements.first, preferences: preferences),
      if (entries.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.noEntries, textAlign: TextAlign.center),
        ),
    ];

    return ListView.builder(
      // Room for the last row to scroll clear of the buttons.
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: header.length + entries.length,
      itemBuilder: (context, index) {
        if (index < header.length) return header[index];
        final i = index - header.length;
        final tile = entries[i].tile;
        if (i > 0 && day(i) == day(i - 1)) return tile;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(day(i),
                  style: Theme.of(context).textTheme.titleSmall),
            ),
            tile,
          ],
        );
      },
    );
  }
}

class _LatestCard extends StatelessWidget {
  final Measurement latest;
  final Preferences preferences;

  const _LatestCard({required this.latest, required this.preferences});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final unit = preferences.unit;
    final estimate = preferences.estimate(latest.centiCelsius, latest.site);
    final level = preferences.level(latest.centiCelsius, latest.site);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.lastMeasurement, style: text.labelLarge),
            Text(l10n.temperatureText(latest.centiCelsius, unit),
                style: text.displayMedium),
            if (estimate != null)
              Text(l10n.estimateValue(l10n.temperatureText(estimate, unit))),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.circle, size: 14, color: levelColor(level)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${l10n.levelName(level)} · '
                      '${l10n.dateTimeText(DateTime.fromMillisecondsSinceEpoch(latest.measuredAtMs))}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
