import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';
import '../../domain/preferences.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../episodes/episode_period.dart';
import '../medication/medication_tile.dart';
import 'fever_chart.dart';

class AnalysisTab extends ConsumerWidget {
  final List<Measurement> measurements;
  final List<Medication> medications;
  final List<Episode> episodes;
  final Preferences preferences;
  final void Function(Medication) onEditMedication;

  const AnalysisTab({
    super.key,
    required this.measurements,
    required this.medications,
    required this.episodes,
    required this.preferences,
    required this.onEditMedication,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final unit = preferences.unit;
    final now = DateTime.now();

    // An episode that was deleted or belongs to another profile.
    var range = ref.watch(selectedRangeProvider);
    if (range is EpisodeRange) {
      final id = range.episodeId;
      if (!episodes.any((e) => e.id == id)) range = LastHours.week;
    }
    final period = switch (range) {
      final LastHours r => r.period(now),
      final CustomDays r => r.period,
      final EpisodeRange r =>
        episodes.firstWhere((e) => e.id == r.episodeId).period(now),
    };

    final points = <FeverPoint>[
      for (final m in measurements.reversed)
        if (DateTime.fromMillisecondsSinceEpoch(m.measuredAtMs) case final at
            when period.contains(at))
          (at: at, centi: preferences.effective(m.centiCelsius, m.site)),
    ];
    final taken = [
      for (final m in medications)
        if (period.contains(DateTime.fromMillisecondsSinceEpoch(m.takenAtMs)))
          m,
    ];
    final stats = FeverStats.of(points);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        _RangeChips(selected: range, episodes: episodes),
        const SizedBox(height: 16),
        if (stats == null)
          Padding(
            padding: const EdgeInsets.all(32),
            child:
                Text(l10n.noMeasurementsInRange, textAlign: TextAlign.center),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
            child: SizedBox(
              height: 260,
              child: FeverChart(
                  period: period,
                  points: points,
                  medications: taken,
                  unit: unit),
            ),
          ),
          if (preferences.correctionEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(l10n.correctedNote, style: text.bodySmall),
            ),
          const SizedBox(height: 8),
          for (final (label, value) in [
            (l10n.statMax, l10n.temperatureText(stats.max, unit)),
            (l10n.statAverage, l10n.temperatureText(stats.average, unit)),
            (l10n.statMin, l10n.temperatureText(stats.min, unit)),
            (l10n.statCount, '${stats.count}'),
            (
              l10n.statFeverTime(l10n.temperatureText(feverThreshold, unit)),
              l10n.durationText(stats.feverTime)
            ),
          ])
            MergeSemantics(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(label)),
                    const SizedBox(width: 16),
                    Text(value, style: text.titleMedium),
                  ],
                ),
              ),
            ),
        ],
        if (taken.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(l10n.medications, style: text.titleSmall),
          ),
          for (final m in taken)
            MedicationTile(m, showDate: true, onTap: onEditMedication),
        ],
      ],
    );
  }
}

class _RangeChips extends ConsumerWidget {
  final AnalysisRange selected;
  final List<Episode> episodes;

  const _RangeChips({required this.selected, required this.episodes});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(selectedRangeProvider.notifier);
    final selected = this.selected;

    Future<void> pickDays() async {
      final now = DateTime.now();
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: now,
        initialDateRange: selected is CustomDays
            ? DateTimeRange(start: selected.first, end: selected.last)
            : null,
      );
      if (picked != null) notifier.select(CustomDays(picked.start, picked.end));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: [
          for (final (label, range) in [
            (l10n.range24h, LastHours.day),
            (l10n.range7d, LastHours.week),
            (l10n.range30d, LastHours.month),
          ])
            ChoiceChip(
              label: Text(label),
              selected: selected == range,
              onSelected: (_) => notifier.select(range),
            ),
          ChoiceChip(
            label: Text(selected is CustomDays
                ? l10n.spanText(selected.first, selected.last)
                : l10n.rangeCustom),
            selected: selected is CustomDays,
            onSelected: (_) => pickDays(),
          ),
          for (final episode in episodes)
            ChoiceChip(
              label: Text(episode.name),
              selected: selected is EpisodeRange &&
                  selected.episodeId == episode.id,
              onSelected: (_) => notifier.select(EpisodeRange(episode.id)),
            ),
        ],
      ),
    );
  }
}
