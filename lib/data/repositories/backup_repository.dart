import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/measurement_site.dart';
import '../db/app_database.dart';

const _backupMarker = 'feverlog_backup';

enum BackupError { notABackup, tooNew }

class BackupFormatException implements Exception {
  final BackupError error;

  const BackupFormatException(this.error);

  @override
  String toString() => 'BackupFormatException(${error.name})';
}

/// The whole database as one JSON document. JSON rather than a copy of the
/// file because an export from an older schema can still be read back.
class BackupRepository {
  final AppDatabase _db;

  BackupRepository(this._db);

  Future<String> export() => _db.transaction(() async {
        final profiles = await _db.select(_db.profiles).get();
        final measurements = await _db.select(_db.measurements).get();
        final settings = await _db.select(_db.appSettings).get();
        return const JsonEncoder.withIndent('  ').convert({
          'format': _backupMarker,
          'schemaVersion': _db.schemaVersion,
          'exportedAtMs': DateTime.now().millisecondsSinceEpoch,
          'profiles': [
            for (final p in profiles)
              {
                'id': p.id,
                'name': p.name,
                'colorIndex': p.colorIndex,
                'birthDate': p.birthDate,
                'createdAtMs': p.createdAtMs,
              },
          ],
          'measurements': [
            for (final m in measurements)
              {
                'id': m.id,
                'profileId': m.profileId,
                'measuredAtMs': m.measuredAtMs,
                'centiCelsius': m.centiCelsius,
                'site': m.site.name,
                'method': m.method.name,
                'note': m.note,
              },
          ],
          'settings': {for (final s in settings) s.settingKey: s.settingValue},
        });
      });

  /// Replaces everything with the contents of [json] and returns the number
  /// of measurements. All or nothing: on any error the old data stays.
  Future<int> import(String json) async {
    final List<ProfilesCompanion> profiles;
    final List<MeasurementsCompanion> measurements;
    final List<AppSettingsCompanion> settings;
    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      if (data['format'] != _backupMarker) {
        throw const BackupFormatException(BackupError.notABackup);
      }
      if (data['schemaVersion'] as int > _db.schemaVersion) {
        throw const BackupFormatException(BackupError.tooNew);
      }
      profiles = [
        for (final p in data['profiles'] as List)
          ProfilesCompanion.insert(
            id: Value(p['id'] as int),
            name: p['name'] as String,
            colorIndex: p['colorIndex'] as int,
            birthDate: Value(p['birthDate'] as String?),
            createdAtMs: p['createdAtMs'] as int,
          ),
      ];
      measurements = [
        for (final m in data['measurements'] as List)
          MeasurementsCompanion.insert(
            id: Value(m['id'] as int),
            profileId: m['profileId'] as int,
            measuredAtMs: m['measuredAtMs'] as int,
            centiCelsius: m['centiCelsius'] as int,
            site: MeasurementSite.values.byName(m['site'] as String),
            method: MeasurementMethod.values.byName(m['method'] as String),
            note: Value(m['note'] as String? ?? ''),
          ),
      ];
      settings = [
        for (final s in (data['settings'] as Map<String, dynamic>).entries)
          AppSettingsCompanion.insert(
              settingKey: s.key, settingValue: s.value as String),
      ];
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      // A cast, a missing key, an unknown name: damaged either way.
      throw const BackupFormatException(BackupError.notABackup);
    }

    await _db.transaction(() async {
      await _db.delete(_db.measurements).go();
      await _db.delete(_db.profiles).go();
      await _db.delete(_db.appSettings).go();
      await _db.batch((b) {
        b.insertAll(_db.profiles, profiles);
        b.insertAll(_db.measurements, measurements);
        b.insertAll(_db.appSettings, settings);
      });
    });
    return measurements.length;
  }
}
