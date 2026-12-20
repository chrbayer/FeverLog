import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';
import '../../domain/preferences.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import 'episode_period.dart';

class EpisodesTab extends ConsumerWidget {
  final List<Episode> episodes;
  final List<Measurement> measurements;
  final Preferences preferences;
  final void Function(Episode) onEdit;

  const EpisodesTab({
    super.key,
    required this.episodes,
    required this.measurements,
    required this.preferences,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (episodes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.noEpisodes, textAlign: TextAlign.center),
        ),
      );
    }
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        for (final episode in episodes)
          ListTile(
            leading: Icon(episode.endedAtMs == null
                ? Icons.sick_outlined
                : Icons.check_circle_outline),
            title: Text(episode.name),
            subtitle: Text([
              l10n.spanText(episode.startedAt, episode.endedAt),
              _summary(l10n, episode.period(now)),
            ].join('\n')),
            trailing: IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.editEpisode,
              onPressed: () => onEdit(episode),
            ),
            onTap: () {
              ref
                  .read(selectedRangeProvider.notifier)
                  .select(EpisodeRange(episode.id));
              ref.read(selectedTabProvider.notifier).select(HomeTab.analysis);
            },
          ),
      ],
    );
  }

  String _summary(AppLocalizations l10n, Period period) {
    final values = [
      for (final m in measurements)
        if (period
            .contains(DateTime.fromMillisecondsSinceEpoch(m.measuredAtMs)))
          preferences.effective(m.centiCelsius, m.site),
    ];
    return [
      l10n.measurementCount(values.length),
      if (values.isNotEmpty)
        l10n.maxValue(l10n.temperatureText(
            values.reduce((a, b) => a > b ? a : b), preferences.unit)),
    ].join(', ');
  }
}
