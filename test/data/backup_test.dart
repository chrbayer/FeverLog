import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/repositories/backup_repository.dart';
import 'package:feverlog/data/repositories/episode_repository.dart';
import 'package:feverlog/data/repositories/measurement_repository.dart';
import 'package:feverlog/data/repositories/medication_repository.dart';
import 'package:feverlog/data/repositories/profile_repository.dart';
import 'package:feverlog/data/repositories/settings_repository.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/domain/medication_kind.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:feverlog/domain/symptom.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final id = await ProfileRepository(db)
        .create(name: 'Änne', colorIndex: 2, birthDate: '2020-02-29');
    await MeasurementRepository(db).add(MeasurementsCompanion.insert(
      profileId: id,
      measuredAtMs: 1000,
      centiCelsius: 3850,
      site: MeasurementSite.ear,
      method: MeasurementMethod.infrared,
      note: const Value('nach dem Schlafen'),
      symptoms: Value(Symptom.encode({Symptom.chills, Symptom.headache})),
    ));
    await EpisodeRepository(db).add(EpisodesCompanion.insert(
        profileId: id, name: 'Grippe', startedAtMs: 500));
    await MedicationRepository(db).add(MedicationsCompanion.insert(
        profileId: id,
        takenAtMs: 1500,
        name: 'Ibuprofen',
        kind: MedicationKind.antipyretic,
        dose: const Value('5 ml')));
    await SettingsRepository(db).setDefaultProfile(id);
  });
  tearDown(() => db.close());

  test('a backup restores everything into an empty database', () async {
    final json = await BackupRepository(db).export();
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    expect(await BackupRepository(other).import(json), 1);
    expect(await other.select(other.profiles).get(),
        await db.select(db.profiles).get());
    expect(await other.select(other.measurements).get(),
        await db.select(db.measurements).get());
    expect(await other.select(other.episodes).get(),
        await db.select(db.episodes).get());
    expect(await other.select(other.medications).get(),
        await db.select(db.medications).get());
    expect(await other.select(other.appSettings).get(),
        await db.select(db.appSettings).get());
  });

  test('a backup from schema 1 can still be read', () async {
    const json = '''
{"format": "feverlog_backup", "schemaVersion": 1, "exportedAtMs": 1,
 "profiles": [{"id": 4, "name": "Alt", "colorIndex": 0, "birthDate": null,
   "createdAtMs": 1}],
 "measurements": [{"id": 9, "profileId": 4, "measuredAtMs": 2,
   "centiCelsius": 3790, "site": "oral", "method": "contact", "note": ""}],
 "settings": {"unit": "celsius"}}''';
    expect(await BackupRepository(db).import(json), 1);
    final row = (await db.select(db.measurements).get()).single;
    expect((row.centiCelsius, row.symptoms), (3790, ''));
    expect(await db.select(db.episodes).get(), isEmpty);
    expect(await db.select(db.medications).get(), isEmpty);
  });

  test('a reminder is part of the backup and goes with its profile', () async {
    final settings = SettingsRepository(db);
    const config = ReminderConfig(mode: ReminderMode.fixedTimes, times: [480]);
    await settings.setReminder(1, config);
    final json = await BackupRepository(db).export();
    await ProfileRepository(db).delete(1);
    expect((await settings.read()).reminders, isEmpty);
    await BackupRepository(db).import(json);
    expect((await settings.read()).reminderFor(1).toJson(), config.toJson());
  });

  test('a bad file leaves the data alone', () async {
    final repository = BackupRepository(db);
    final good = await repository.export();
    repository.check(good);
    final bad = {
      'nonsense': BackupError.notABackup,
      '[]': BackupError.notABackup,
      '{"format":"other"}': BackupError.notABackup,
      good.replaceFirst('"ear"', '"toe"'): BackupError.notABackup,
      good.replaceFirst('"schemaVersion": $currentSchemaVersion', '"schemaVersion": 999'):
          BackupError.tooNew,
    };
    for (final MapEntry(key: json, value: error) in bad.entries) {
      expect(
          () => repository.check(json),
          throwsA(isA<BackupFormatException>()
              .having((e) => e.error, 'error', error)));
      await expectLater(
          repository.import(json),
          throwsA(isA<BackupFormatException>()
              .having((e) => e.error, 'error', error)));
    }
    // Readable, but a measurement without its profile: fails mid-write.
    await expectLater(
        repository.import(
            good.replaceFirst('"profileId": 1', '"profileId": 77')),
        throwsA(anything));
    expect(await db.select(db.profiles).get(), hasLength(1));
    expect(await db.select(db.measurements).get(), hasLength(1));
  });

  test('delete can be undone, a profile takes its measurements along',
      () async {
    final repository = MeasurementRepository(db);
    final row = (await db.select(db.measurements).get()).single;
    await repository.delete(row.id);
    expect(await db.select(db.measurements).get(), isEmpty);
    await repository.restore(row);
    expect(await db.select(db.measurements).get(), [row]);

    final profiles = ProfileRepository(db);
    expect(await profiles.measurementCount(row.profileId), 1);
    await profiles.delete(row.profileId);
    expect(await db.select(db.measurements).get(), isEmpty);
    expect(await db.select(db.episodes).get(), isEmpty);
    expect(await db.select(db.medications).get(), isEmpty);
  });
}
