import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/preferences.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../measurement/measurement_editor_screen.dart';
import '../profiles/profile_avatar.dart';
import '../profiles/profile_editor_screen.dart';
import '../profiles/profile_sheet.dart';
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
    return _ProfileHome(profile: active, preferences: preferences.value!);
  }
}

class _ProfileHome extends ConsumerWidget {
  final Profile profile;
  final Preferences preferences;

  const _ProfileHome({required this.profile, required this.preferences});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final measurements = ref.watch(measurementsProvider(profile.id));
    final rows = measurements.value;

    void open([Measurement? measurement]) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => MeasurementEditorScreen(
                  profile: profile,
                  unit: preferences.unit,
                  measurement: measurement,
                  previous: rows?.firstOrNull,
                )));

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
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: rows == null ? null : open,
        icon: const Icon(Icons.add),
        label: Text(l10n.addMeasurement),
      ),
      body: switch (rows) {
        null => Center(
            child: measurements.hasError ? Text(l10n.loadError) : null),
        [] => Center(child: Text(l10n.noMeasurements)),
        _ => _MeasurementList(
            rows: rows, preferences: preferences, onTap: open),
      },
    );
  }
}

class _MeasurementList extends StatelessWidget {
  final List<Measurement> rows;
  final Preferences preferences;
  final void Function(Measurement) onTap;

  const _MeasurementList(
      {required this.rows, required this.preferences, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    String day(int i) => l10n.dayText(
        DateTime.fromMillisecondsSinceEpoch(rows[i].measuredAtMs), now);

    return ListView.builder(
      // Room for the last row to scroll clear of the button.
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: rows.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _LatestCard(latest: rows.first, preferences: preferences);
        }
        final i = index - 1;
        final tile = _MeasurementTile(
            row: rows[i], preferences: preferences, onTap: onTap);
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

class _MeasurementTile extends StatelessWidget {
  final Measurement row;
  final Preferences preferences;
  final void Function(Measurement) onTap;

  const _MeasurementTile(
      {required this.row, required this.preferences, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unit = preferences.unit;
    final level = preferences.level(row.centiCelsius, row.site);
    final estimate = preferences.estimate(row.centiCelsius, row.site);
    final at = DateTime.fromMillisecondsSinceEpoch(row.measuredAtMs);
    return ListTile(
      leading: Icon(Icons.thermostat,
          color: levelColor(level), semanticLabel: l10n.levelName(level)),
      title: Text([
        l10n.temperatureText(row.centiCelsius, unit),
        if (estimate != null)
          l10n.estimateValue(l10n.temperatureText(estimate, unit)),
      ].join(' · ')),
      subtitle: Text([
        '${l10n.siteName(row.site)}, ${l10n.methodName(row.method)}',
        if (row.note.isNotEmpty) row.note,
      ].join('\n')),
      trailing: Text(l10n.timeText(at)),
      onTap: () => onTap(row),
    );
  }
}
