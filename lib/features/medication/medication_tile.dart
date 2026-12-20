import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../l10n/l10n.dart';

class MedicationTile extends StatelessWidget {
  final Medication medication;
  final bool showDate;
  final void Function(Medication) onTap;

  const MedicationTile(this.medication,
      {super.key, this.showDate = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = DateTime.fromMillisecondsSinceEpoch(medication.takenAtMs);
    return ListTile(
      leading: Icon(Icons.medication_outlined,
          color: Theme.of(context).colorScheme.tertiary,
          semanticLabel: l10n.medication),
      title: Text([
        medication.name,
        if (medication.dose.isNotEmpty) medication.dose,
      ].join(' · ')),
      subtitle: Text([
        l10n.kindName(medication.kind),
        if (showDate) l10n.dateText(at),
        if (medication.note.isNotEmpty) medication.note,
      ].join('\n')),
      trailing: Text(l10n.timeText(at)),
      onTap: () => onTap(medication),
    );
  }
}
