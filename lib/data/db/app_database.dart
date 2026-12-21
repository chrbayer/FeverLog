import 'package:drift/drift.dart';

import '../../domain/measurement_site.dart';
import '../../domain/medication_kind.dart';
import '../../domain/symptom.dart';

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

  /// Since schema 3: [Symptom] names, see [Symptom.encode]. Last, where
  /// adding a column puts it. Plain text, so rows compare by value.
  TextColumn get symptoms => text().withDefault(const Constant(''))();
}

/// An illness as a span of time. Measurements and medications belong to it by
/// their time, so moving a boundary regroups them without touching a row.
class Episodes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get startedAtMs => integer()();

  /// Null while it is still going on.
  IntColumn get endedAtMs => integer().nullable()();
}

@TableIndex(name: 'medications_profile_time', columns: {#profileId, #takenAtMs})
class Medications extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get takenAtMs => integer()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<MedicationKind>()();

  /// As written on the package: "250 mg", "5 ml".
  TextColumn get dose => text().withDefault(const Constant(''))();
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
const currentSchemaVersion = 3;

@DriftDatabase(
    tables: [Profiles, Measurements, Episodes, Medications, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // Never drop and recreate here: failing to open keeps the data,
        // starting over does not.
        onUpgrade: (m, from, to) => transaction(() async {
          if (from > to) {
            throw StateError('No migration from schema $from to $to');
          }
          if (from < 2) {
            await m.createTable(episodes);
            await m.createTable(medications);
            await m.createIndex(medicationsProfileTime);
          }
          if (from < 3) {
            await m.addColumn(measurements, measurements.symptoms);
          }
          // Inside the transaction: tables and version change together or
          // not at all, so an interrupted update can simply run again.
          await customStatement('PRAGMA user_version = $to');
        }),
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}
