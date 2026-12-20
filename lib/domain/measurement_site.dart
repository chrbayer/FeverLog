/// Stored by name: renaming a value here would orphan existing rows.
enum MeasurementSite {
  rectal,
  oral,
  ear,
  forehead,
  armpit;

  /// What a thermometer for this site usually is; only a preselection.
  MeasurementMethod get usualMethod => switch (this) {
        ear || forehead => MeasurementMethod.infrared,
        rectal || oral || armpit => MeasurementMethod.contact,
      };
}

/// Stored by name, like [MeasurementSite].
enum MeasurementMethod { contact, infrared }
