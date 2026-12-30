/// What the letters at the medication lines of the chart stand for, such as
/// "I = Ibuprofen · P = Paracetamol, Pantoprazol". Each name comes once,
/// however it was capitalised.
String medicationLegend(
    Iterable<String> names, String Function(String name) initialOf) {
  final byInitial = <String, Map<String, String>>{};
  for (final name in names) {
    final shown = name.trim();
    if (shown.isEmpty) continue;
    byInitial
        .putIfAbsent(initialOf(shown), () => {})
        .putIfAbsent(shown.toLowerCase(), () => shown);
  }
  return [
    for (final MapEntry(:key, :value) in byInitial.entries)
      [if (key.isNotEmpty) key, value.values.join(', ')].join('\u00A0=\u00A0'),
  ].join(' · ');
}
