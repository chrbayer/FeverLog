import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Date and time side by side, each opening its picker. Nothing recorded in
/// this app lies in the future, so later days are not offered.
class DateTimeButtons extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  const DateTimeButtons({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value.isAfter(now) ? now : value,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked == null || !context.mounted) return;
    // Unchanged stays the very same moment, also in the hour that comes twice
    // when the clocks go back.
    if (DateUtils.isSameDay(picked, value)) return onChanged(value);
    onChanged(DateTime(
        picked.year, picked.month, picked.day, value.hour, value.minute));
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(value));
    if (picked == null || !context.mounted) return;
    if (picked == TimeOfDay.fromDateTime(value)) return onChanged(value);
    onChanged(DateTime(
        value.year, value.month, value.day, picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = l10n.dateText(value);
    final time = l10n.timeText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(date, semanticsLabel: '${l10n.date} $date'),
                onPressed: () => _pickDate(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.schedule),
                label: Text(time, semanticsLabel: '${l10n.time} $time'),
                onPressed: () => _pickTime(context),
              ),
            ),
          ],
        ),
        if (errorText != null)
          Text(errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ],
    );
  }
}
