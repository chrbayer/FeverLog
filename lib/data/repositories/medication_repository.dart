import 'package:drift/drift.dart';

import '../db/app_database.dart';

class MedicationRepository {
  final AppDatabase _db;

  MedicationRepository(this._db);

  /// Newest first.
  Stream<List<Medication>> watchFor(int profileId) =>
      (_db.select(_db.medications)
            ..where((r) => r.profileId.equals(profileId))
            ..orderBy([
              (r) => OrderingTerm.desc(r.takenAtMs),
              (r) => OrderingTerm.desc(r.id),
            ]))
          .watch();

  Future<int> add(MedicationsCompanion row) => _db.into(_db.medications).insert(row);

  Future<void> update(Medication row) => _db.update(_db.medications).replace(row);

  Future<void> delete(int id) =>
      (_db.delete(_db.medications)..where((r) => r.id.equals(id))).go();

  /// Undo for [delete]: the same row under the same id.
  Future<void> restore(Medication row) => _db.into(_db.medications).insert(row);
}
