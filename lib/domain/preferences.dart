import 'measurement_site.dart';
import 'reminder.dart';
import 'temperature.dart';

/// Starting points in hundredths of a degree, relative to a rectal reading.
/// There is no generally valid conversion; ear and forehead vary too much
/// with device and handling to suggest anything but zero.
const defaultCorrections = <MeasurementSite, int>{
  MeasurementSite.rectal: 0,
  MeasurementSite.oral: 30,
  MeasurementSite.ear: 0,
  MeasurementSite.forehead: 0,
  MeasurementSite.armpit: 50,
};

class Preferences {
  final int? defaultProfileId;
  final TemperatureUnit unit;
  final bool correctionEnabled;
  final Map<MeasurementSite, int> corrections;
  final DateTime? lastBackupAt;

  /// Ids of the profiles without medication lines in the chart and in the
  /// report: whoever takes something every day may not want one for each.
  final Set<int> medicationLinesHidden;

  /// By profile id; a missing one is off.
  final Map<int, ReminderConfig> reminders;

  const Preferences({
    this.defaultProfileId,
    this.unit = TemperatureUnit.celsius,
    this.correctionEnabled = false,
    this.corrections = defaultCorrections,
    this.lastBackupAt,
    this.medicationLinesHidden = const {},
    this.reminders = const {},
  });

  ReminderConfig reminderFor(int profileId) =>
      reminders[profileId] ?? const ReminderConfig();

  bool medicationLinesFor(int profileId) =>
      !medicationLinesHidden.contains(profileId);

  /// The estimated core temperature, or null where no correction applies.
  /// Never stored: the measured value stays what the thermometer said.
  int? estimate(int centiCelsius, MeasurementSite site) {
    final offset = corrections[site] ?? 0;
    if (!correctionEnabled || offset == 0) return null;
    return centiCelsius + offset;
  }

  /// The estimate where there is one, else the reading itself: what
  /// readings from different sites are compared by.
  int effective(int centiCelsius, MeasurementSite site) =>
      estimate(centiCelsius, site) ?? centiCelsius;

  FeverLevel level(int centiCelsius, MeasurementSite site) =>
      FeverLevel.of(effective(centiCelsius, site));
}
