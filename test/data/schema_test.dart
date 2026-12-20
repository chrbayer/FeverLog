import 'dart:io';

import 'package:drift/native.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/db/open_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// The measurements on a phone are in exactly the schema of the version that
/// wrote them. These tests keep the tables from changing unnoticed.
void main() {
  test('the tables match the recorded schema of this version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = await db
        .customSelect("SELECT sql FROM sqlite_master WHERE sql IS NOT NULL "
            "AND name NOT LIKE 'sqlite_%' ORDER BY type DESC, name")
        .get();
    final schema = '${rows.map((r) => r.read<String>('sql')).join(';\n')};\n';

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
