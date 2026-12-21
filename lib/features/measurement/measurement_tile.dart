import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/preferences.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

class MeasurementTile extends StatelessWidget {
  final Measurement row;
  final Preferences preferences;
  final bool showDate;
  final void Function(Measurement) onTap;

  const MeasurementTile(
      {super.key,
      required this.row,
      required this.preferences,
      this.showDate = false,
      required this.onTap});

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
        if (showDate) l10n.dateText(at),
        if (row.symptoms.isNotEmpty) l10n.symptomList(row.symptoms),
        if (row.note.isNotEmpty) row.note,
      ].join('\n')),
      trailing: Text(l10n.timeText(at)),
      onTap: () => onTap(row),
    );
  }
}
