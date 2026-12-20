import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app_database.dart';

Future<File> databaseFile() async {
  final dir = await getApplicationSupportDirectory();
  return File('${dir.path}/feverlog.sqlite');
}

/// Opens the database, migration included, so that a failure surfaces here
/// and not in the first screen that happens to ask for something.
Future<AppDatabase> openAppDatabase() async {
  final file = await databaseFile();
  snapshotBeforeMigration(file, currentSchemaVersion);
  final db = AppDatabase(driftDatabase(
    name: 'feverlog',
    native: DriftNativeOptions(databasePath: () async => file.path),
  ));
  try {
    await db.customSelect('SELECT 1').get();
  } catch (_) {
    await db.close();
    rethrow;
  }
  return db;
}

/// Keeps a copy of the database as it was before an app update changes its
/// schema. Returns the copy, or null when no migration is due.
File? snapshotBeforeMigration(File file, int targetVersion) {
  if (!file.existsSync()) return null;
  final raw = sqlite3.open(file.path);
  try {
    final version = raw.userVersion;
    if (version == 0 || version >= targetVersion) return null;
    final copy = File('${file.path}.v$version.bak');
    // Left by an earlier attempt that failed: that one is the original.
    if (copy.existsSync()) return copy;
    final partial = File('${copy.path}.tmp');
    if (partial.existsSync()) partial.deleteSync();
    // VACUUM INTO rather than a file copy: it includes a pending WAL.
    raw.execute('VACUUM INTO ?', [partial.path]);
    return partial.renameSync(copy.path);
  } finally {
    raw.close();
  }
}
