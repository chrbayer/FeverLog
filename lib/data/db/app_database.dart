import 'package:drift/drift.dart';

import '../../domain/measurement_site.dart';

part 'app_database.g.dart';

/// Timestamps are epoch milliseconds, temperatures hundredths of a degree
/// Celsius.
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get colorIndex => integer()();

  /// A calendar date as yyyy-MM-dd: a birthday has no time zone.
  TextColumn get birthDate => text().nullable()();
  IntColumn get createdAtMs => integer()();
}

@TableIndex(name: 'measurements_profile_time', columns: {#profileId, #measuredAtMs})
class Measurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get measuredAtMs => integer()();

  /// Always the value the thermometer showed, never a corrected one.
  IntColumn get centiCelsius => integer()();
  TextColumn get site => textEnum<MeasurementSite>()();
  TextColumn get method => textEnum<MeasurementMethod>()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

class AppSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();

  @override
  Set<Column> get primaryKey => {settingKey};
}

/// Real measurements live in this database. Any change to the tables needs a
/// higher [schemaVersion], a step in `onUpgrade`, a new file in
/// `test/data/schemas/` and a migration test; schema_test.dart insists.
const currentSchemaVersion = 1;

@DriftDatabase(tables: [Profiles, Measurements, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // Never drop and recreate here: failing to open keeps the data,
        // starting over does not.
        onUpgrade: (m, from, to) async =>
            throw StateError('No migration from schema $from to $to'),
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}
