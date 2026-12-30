import 'dart:convert';

import '../../domain/measurement_site.dart';
import '../../domain/preferences.dart';
import '../../domain/reminder.dart';
import '../../domain/temperature.dart';
import '../db/app_database.dart';

class SettingsRepository {
  final AppDatabase _db;

  SettingsRepository(this._db);

  static String _correctionKey(MeasurementSite site) =>
      'correction.${site.name}';

  static const _reminderPrefix = 'reminder.';

  /// One setting per profile, as JSON.
  static String reminderKey(int profileId) => '$_reminderPrefix$profileId';

  static const _medicationLinesPrefix = 'medicationLines.';

  static String medicationLinesKey(int profileId) =>
      '$_medicationLinesPrefix$profileId';

  Stream<Preferences> watch() =>
      _db.select(_db.appSettings).watch().map(_parse);

  Future<Preferences> read() async =>
      _parse(await _db.select(_db.appSettings).get());

  static Preferences _parse(List<AppSetting> rows) {
    final values = {for (final r in rows) r.settingKey: r.settingValue};
    int? number(String key) => int.tryParse(values[key] ?? '');
    final backupMs = number('lastBackupAtMs');
    return Preferences(
      defaultProfileId: number('defaultProfileId'),
      unit: TemperatureUnit.values.asNameMap()[values['unit']] ??
          TemperatureUnit.celsius,
      correctionEnabled: values['correctionEnabled'] == 'true',
      medicationLinesHidden: {
        for (final MapEntry(:key, :value) in values.entries)
          if (key.startsWith(_medicationLinesPrefix) && value == 'false')
            ?int.tryParse(key.substring(_medicationLinesPrefix.length)),
      },
      corrections: {
        for (final site in MeasurementSite.values)
          site: number(_correctionKey(site)) ?? defaultCorrections[site]!,
      },
      lastBackupAt: backupMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(backupMs),
      reminders: {
        for (final MapEntry(:key, :value) in values.entries)
          if (key.startsWith(_reminderPrefix))
            ?int.tryParse(key.substring(_reminderPrefix.length)):
                _parseReminder(value),
      },
    );
  }

  static ReminderConfig _parseReminder(String value) {
    try {
      return ReminderConfig.fromJson(jsonDecode(value));
    } on FormatException {
      return const ReminderConfig();
    }
  }

  Future<void> _set(String key, Object value) =>
      _db.into(_db.appSettings).insertOnConflictUpdate(AppSettingsCompanion
          .insert(settingKey: key, settingValue: '$value'));

  Future<void> setDefaultProfile(int id) => _set('defaultProfileId', id);
  Future<void> setUnit(TemperatureUnit unit) => _set('unit', unit.name);
  Future<void> setCorrectionEnabled(bool on) => _set('correctionEnabled', on);
  Future<void> setMedicationLines(int profileId, bool on) =>
      _set(medicationLinesKey(profileId), on);
  Future<void> setCorrection(MeasurementSite site, int centi) =>
      _set(_correctionKey(site), centi);
  Future<void> setReminder(int profileId, ReminderConfig config) =>
      _set(reminderKey(profileId), jsonEncode(config.toJson()));
  Future<void> setLastBackup(DateTime at) =>
      _set('lastBackupAtMs', at.millisecondsSinceEpoch);
}
