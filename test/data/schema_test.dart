import 'dart:io';

import 'package:drift/native.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/db/open_database.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

Future<String> schemaOf(AppDatabase db) async {
  final rows = await db
      .customSelect("SELECT sql FROM sqlite_master WHERE sql IS NOT NULL "
          "AND name NOT LIKE 'sqlite_%' ORDER BY type DESC, name")
      .get();
  return '${rows.map((r) => r.read<String>('sql')).join(';\n')};\n';
}

/// The measurements on a phone are in exactly the schema of the version that
/// wrote them. These tests keep the tables from changing unnoticed.
void main() {
  test('the tables match the recorded schema of this version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final schema = await schemaOf(db);

    final file = File('test/data/schemas/v$currentSchemaVersion.sql');
    // Only ever writes a new version; a recorded one is never replaced.
    if (!file.existsSync() &&
        Platform.environment['RECORD_SCHEMA'] == '1') {
      file.createSync(recursive: true);
      file.writeAsStringSync(schema);
    }
    expect(file.existsSync(), isTrue,
        reason: 'record it with RECORD_SCHEMA=1 flutter test');
    expect(schema, file.readAsStringSync(),
        reason: 'raise currentSchemaVersion and write a migration');
  });

  for (var from = 1; from < currentSchemaVersion; from++) {
    test('data from schema $from survives the migration', () async {
      final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
        raw.execute(File('test/data/schemas/v$from.sql').readAsStringSync());
        raw.execute('''
          INSERT INTO profiles VALUES (3, 'Mia', 2, '2020-02-29', 5);
          INSERT INTO measurements
            VALUES (7, 3, 1000, 3850, 'ear', 'infrared', 'nachts');
          INSERT INTO app_settings VALUES ('defaultProfileId', '3');
        ''');
        raw.userVersion = from;
      }));
      addTearDown(db.close);

      final profile = (await db.select(db.profiles).get()).single;
      expect((profile.id, profile.name, profile.birthDate),
          (3, 'Mia', '2020-02-29'));
      final row = (await db.select(db.measurements).get()).single;
      expect((row.id, row.profileId, row.measuredAtMs, row.centiCelsius),
          (7, 3, 1000, 3850));
      expect((row.site, row.method, row.note),
          (MeasurementSite.ear, MeasurementMethod.infrared, 'nachts'));
      expect(row.symptoms, '');
      expect((await db.select(db.appSettings).get()).single.settingValue, '3');
      expect(await schemaOf(db),
          File('test/data/schemas/v$currentSchemaVersion.sql')
              .readAsStringSync(),
          reason: 'migrated and fresh databases must be the same');
    });
  }

  group('snapshotBeforeMigration', () {
    late Directory dir;
    late File file;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('feverlog');
      file = File('${dir.path}/feverlog.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    void create(int version) {
      final raw = sqlite3.open(file.path);
      raw.execute('CREATE TABLE t (v); INSERT INTO t VALUES (38);');
      raw.userVersion = version;
      raw.close();
    }

    test('does nothing without a file or without a migration', () {
      expect(snapshotBeforeMigration(file, 2), isNull);
      create(2);
      expect(snapshotBeforeMigration(file, 2), isNull);
      expect(dir.listSync(), hasLength(1));
    });

    test('copies the data and keeps the first copy', () {
      create(1);
      final copy = snapshotBeforeMigration(file, 2)!;
      final raw = sqlite3.open(copy.path);
      expect(raw.select('SELECT v FROM t').single['v'], 38);
      raw.close();

      final damaged = sqlite3.open(file.path)..execute('DELETE FROM t');
      damaged.close();
      final again = sqlite3.open(snapshotBeforeMigration(file, 2)!.path);
      expect(again.select('SELECT v FROM t'), hasLength(1));
      again.close();
    });
  });

  test('data survives closing and reopening', () async {
    final dir = Directory.systemTemp.createTempSync('feverlog');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/feverlog.sqlite');
    final first = AppDatabase(NativeDatabase(file));
    await first.into(first.profiles).insert(ProfilesCompanion.insert(
        name: 'A', colorIndex: 0, createdAtMs: 0));
    await first.close();
    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    expect(await second.select(second.profiles).get(), hasLength(1));
  });
}
