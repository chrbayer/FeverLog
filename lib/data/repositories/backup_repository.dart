import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/measurement_site.dart';
import '../../domain/symptom.dart';
import '../../domain/medication_kind.dart';
import '../db/app_database.dart';

const _backupMarker = 'feverlog_backup';

enum BackupError { notABackup, tooNew, wrongPassword }

class BackupFormatException implements Exception {
  final BackupError error;

  const BackupFormatException(this.error);

  @override
  String toString() => 'BackupFormatException(${error.name})';
}

/// The whole database as one JSON document. JSON rather than a copy of the
/// file because an export from an older schema can still be read back.
typedef _Contents = ({
  List<ProfilesCompanion> profiles,
  List<MeasurementsCompanion> measurements,
  List<EpisodesCompanion> episodes,
  List<MedicationsCompanion> medications,
  List<AppSettingsCompanion> settings,
});

class BackupRepository {
  final AppDatabase _db;

  BackupRepository(this._db);

  Future<String> export() => _db.transaction(() async {
    final profiles = await _db.select(_db.profiles).get();
    final measurements = await _db.select(_db.measurements).get();
    final episodes = await _db.select(_db.episodes).get();
    final medications = await _db.select(_db.medications).get();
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
            'symptoms': [for (final s in Symptom.decode(m.symptoms)) s.name],
          },
      ],
      'episodes': [
        for (final e in episodes)
          {
            'id': e.id,
            'profileId': e.profileId,
            'name': e.name,
            'startedAtMs': e.startedAtMs,
            'endedAtMs': e.endedAtMs,
          },
      ],
      'medications': [
        for (final m in medications)
          {
            'id': m.id,
            'profileId': m.profileId,
            'takenAtMs': m.takenAtMs,
            'name': m.name,
            'kind': m.kind.name,
            'dose': m.dose,
            'note': m.note,
          },
      ],
      'settings': {for (final s in settings) s.settingKey: s.settingValue},
    });
  });

  _Contents _parse(String json) {
    final List<ProfilesCompanion> profiles;
    final List<MeasurementsCompanion> measurements;
    final List<EpisodesCompanion> episodes;
    final List<MedicationsCompanion> medications;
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
            // Missing in backups before schema 3.
            symptoms: Value(
              Symptom.encode(
                Symptom.fromNames(m['symptoms'] as List? ?? const []),
              ),
            ),
          ),
      ];
      // Both missing in backups from schema 1.
      episodes = [
        for (final e in data['episodes'] as List? ?? const [])
          EpisodesCompanion.insert(
            id: Value(e['id'] as int),
            profileId: e['profileId'] as int,
            name: e['name'] as String,
            startedAtMs: e['startedAtMs'] as int,
            endedAtMs: Value(e['endedAtMs'] as int?),
          ),
      ];
      medications = [
        for (final m in data['medications'] as List? ?? const [])
          MedicationsCompanion.insert(
            id: Value(m['id'] as int),
            profileId: m['profileId'] as int,
            takenAtMs: m['takenAtMs'] as int,
            name: m['name'] as String,
            kind: MedicationKind.values.byName(m['kind'] as String),
            dose: Value(m['dose'] as String? ?? ''),
            note: Value(m['note'] as String? ?? ''),
          ),
      ];
      settings = [
        for (final s in (data['settings'] as Map<String, dynamic>).entries)
          AppSettingsCompanion.insert(
            settingKey: s.key,
            settingValue: s.value as String,
          ),
      ];
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      // A cast, a missing key, an unknown name: damaged either way.
      throw const BackupFormatException(BackupError.notABackup);
    }
    return (
      profiles: profiles,
      measurements: measurements,
      episodes: episodes,
      medications: medications,
      settings: settings,
    );
  }

  /// Throws a [BackupFormatException] if [json] cannot be restored, before
  /// anyone is asked to replace their data with it.
  void check(String json) => _parse(json);

  /// Replaces everything with the contents of [json] and returns the number
  /// of measurements. All or nothing: on any error the old data stays.
  Future<int> import(String json) async {
    final (:profiles, :measurements, :episodes, :medications, :settings) =
        _parse(json);

    await _db.transaction(() async {
      await _db.delete(_db.measurements).go();
      await _db.delete(_db.episodes).go();
      await _db.delete(_db.medications).go();
      await _db.delete(_db.profiles).go();
      await _db.delete(_db.appSettings).go();
      await _db.batch((b) {
        b.insertAll(_db.profiles, profiles);
        b.insertAll(_db.measurements, measurements);
        b.insertAll(_db.episodes, episodes);
        b.insertAll(_db.medications, medications);
        b.insertAll(_db.appSettings, settings);
      });
    });
    return measurements.length;
  }
}
