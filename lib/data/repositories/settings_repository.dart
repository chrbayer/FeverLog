import '../../domain/measurement_site.dart';
import '../../domain/preferences.dart';
import '../../domain/temperature.dart';
import '../db/app_database.dart';

class SettingsRepository {
  final AppDatabase _db;

  SettingsRepository(this._db);

  static String _correctionKey(MeasurementSite site) =>
      'correction.${site.name}';

  Stream<Preferences> watch() =>
      _db.select(_db.appSettings).watch().map((rows) {
        final values = {for (final r in rows) r.settingKey: r.settingValue};
        int? number(String key) => int.tryParse(values[key] ?? '');
        final backupMs = number('lastBackupAtMs');
        return Preferences(
          defaultProfileId: number('defaultProfileId'),
          unit: TemperatureUnit.values.asNameMap()[values['unit']] ??
              TemperatureUnit.celsius,
          correctionEnabled: values['correctionEnabled'] == 'true',
          corrections: {
            for (final site in MeasurementSite.values)
              site: number(_correctionKey(site)) ?? defaultCorrections[site]!,
          },
          lastBackupAt: backupMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(backupMs),
        );
      });

  Future<void> _set(String key, Object value) =>
      _db.into(_db.appSettings).insertOnConflictUpdate(AppSettingsCompanion
          .insert(settingKey: key, settingValue: '$value'));

  Future<void> setDefaultProfile(int id) => _set('defaultProfileId', id);
  Future<void> setUnit(TemperatureUnit unit) => _set('unit', unit.name);
  Future<void> setCorrectionEnabled(bool on) => _set('correctionEnabled', on);
  Future<void> setCorrection(MeasurementSite site, int centi) =>
      _set(_correctionKey(site), centi);
  Future<void> setLastBackup(DateTime at) =>
      _set('lastBackupAtMs', at.millisecondsSinceEpoch);
}
