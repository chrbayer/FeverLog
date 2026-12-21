/// Common companions of a fever, ticked off with a measurement. Stored by
/// name, like `MeasurementSite`: renaming a value would lose it in old rows.
enum Symptom {
  chills,
  sweating,
  headache,
  bodyAches,
  soreThroat,
  cough,
  nausea,
  fatigue;

  /// Comma separated names in declaration order, '' for none.
  static String encode(Set<Symptom> symptoms) => [
    for (final s in values)
      if (symptoms.contains(s)) s.name,
  ].join(',');

  /// Skips names it does not know, so a damaged value never hides a reading.
  static Set<Symptom> decode(String text) => {
    for (final name in text.split(','))
      ?_byName[name.trim()],
  };

  static Set<Symptom> fromNames(Iterable<Object?> names) => {
    for (final name in names) ?_byName[name],
  };

  static final _byName = {for (final s in values) s.name: s};
}
