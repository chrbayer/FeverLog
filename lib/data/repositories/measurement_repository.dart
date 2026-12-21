import 'package:drift/drift.dart';

import '../db/app_database.dart';

class MeasurementRepository {
  final AppDatabase _db;

  MeasurementRepository(this._db);

  SimpleSelectStatement<$MeasurementsTable, Measurement> _newestFirst(
    int profileId,
  ) => _db.select(_db.measurements)
    ..where((m) => m.profileId.equals(profileId))
    ..orderBy([
      (m) => OrderingTerm.desc(m.measuredAtMs),
      (m) => OrderingTerm.desc(m.id),
    ]);

  /// Newest first.
  Stream<List<Measurement>> watchFor(int profileId) =>
      _newestFirst(profileId).watch();

  Future<Measurement?> latestFor(int profileId) =>
      (_newestFirst(profileId)..limit(1)).getSingleOrNull();

  Future<int> add(MeasurementsCompanion measurement) =>
      _db.into(_db.measurements).insert(measurement);

  Future<void> update(Measurement measurement) =>
      _db.update(_db.measurements).replace(measurement);

  Future<void> delete(int id) =>
      (_db.delete(_db.measurements)..where((m) => m.id.equals(id))).go();

  /// Undo for [delete]: the same row under the same id.
  Future<void> restore(Measurement measurement) =>
      _db.into(_db.measurements).insert(measurement);
}
