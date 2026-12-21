import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/measurement_site.dart';
import '../domain/medication_kind.dart';
import '../domain/symptom.dart';
import '../domain/temperature.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The device's language where the app has it, English for everything else.
Locale resolveAppLocale(Locale? device, Iterable<Locale> supported) =>
    supported.firstWhere(
      (l) => l.languageCode == device?.languageCode,
      orElse: () => const Locale('en'),
    );

extension Texts on AppLocalizations {
  String siteName(MeasurementSite site) => switch (site) {
        MeasurementSite.rectal => siteRectal,
        MeasurementSite.oral => siteOral,
        MeasurementSite.ear => siteEar,
        MeasurementSite.forehead => siteForehead,
        MeasurementSite.armpit => siteArmpit,
      };

  String methodName(MeasurementMethod method) => switch (method) {
        MeasurementMethod.contact => methodContact,
        MeasurementMethod.infrared => methodInfrared,
      };

  String symptomName(Symptom symptom) => switch (symptom) {
        Symptom.chills => symptomChills,
        Symptom.sweating => symptomSweating,
        Symptom.headache => symptomHeadache,
        Symptom.bodyAches => symptomBodyAches,
        Symptom.soreThroat => symptomSoreThroat,
        Symptom.cough => symptomCough,
        Symptom.nausea => symptomNausea,
        Symptom.fatigue => symptomFatigue,
      };

  /// The ticked symptoms of a stored row, in their fixed order.
  String symptomList(String stored) =>
      Symptom.decode(stored).map(symptomName).join(', ');

  String kindName(MedicationKind kind) => switch (kind) {
        MedicationKind.antipyretic => kindAntipyretic,
        MedicationKind.antibiotic => kindAntibiotic,
        MedicationKind.cortisone => kindCortisone,
        MedicationKind.other => kindOther,
      };

  String durationText(Duration d) =>
      durationHm(d.inHours, d.inMinutes.remainder(60));

  /// "since …" while [to] is open.
  String spanText(DateTime from, DateTime? to) =>
      to == null ? since(dateText(from)) : '${dateText(from)} – ${dateText(to)}';

  String levelName(FeverLevel level) => switch (level) {
        FeverLevel.none => levelNone,
        FeverLevel.elevated => levelElevated,
        FeverLevel.fever => levelFever,
        FeverLevel.high => levelHigh,
      };

  String unitSymbol(TemperatureUnit unit) => switch (unit) {
        TemperatureUnit.celsius => '°C',
        TemperatureUnit.fahrenheit => '°F',
      };

  /// The bare number, as it also goes into the input field.
  String temperatureNumber(int centi, TemperatureUnit unit) =>
      NumberFormat('0.0', localeName).format(centiCelsiusTo(unit, centi));

  String temperatureText(int centi, TemperatureUnit unit) =>
      '${temperatureNumber(centi, unit)} ${unitSymbol(unit)}';

  String timeText(DateTime at) => DateFormat.jm(localeName).format(at);
  String minuteText(int minuteOfDay) =>
      timeText(DateTime(2000, 1, 1, minuteOfDay ~/ 60, minuteOfDay % 60));
  String dateText(DateTime at) => DateFormat.yMMMd(localeName).format(at);
  String dateTimeText(DateTime at) => '${dateText(at)}, ${timeText(at)}';

  String dayText(DateTime day, DateTime now) {
    final date = DateTime.utc(day.year, day.month, day.day);
    final today = DateTime.utc(now.year, now.month, now.day);
    return switch (today.difference(date).inDays) {
      0 => this.today,
      1 => yesterday,
      _ => DateFormat.yMMMEd(localeName).format(day),
    };
  }
}
