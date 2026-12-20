import 'package:drift/drift.dart';

import '../db/app_database.dart';

class EpisodeRepository {
  final AppDatabase _db;

  EpisodeRepository(this._db);

  /// Newest first.
  Stream<List<Episode>> watchFor(int profileId) =>
      (_db.select(_db.episodes)
            ..where((r) => r.profileId.equals(profileId))
            ..orderBy([
              (r) => OrderingTerm.desc(r.startedAtMs),
              (r) => OrderingTerm.desc(r.id),
            ]))
          .watch();

  Future<int> add(EpisodesCompanion row) => _db.into(_db.episodes).insert(row);

  Future<void> update(Episode row) => _db.update(_db.episodes).replace(row);

  Future<void> delete(int id) =>
      (_db.delete(_db.episodes)..where((r) => r.id.equals(id))).go();

  /// Undo for [delete]: the same row under the same id.
  Future<void> restore(Episode row) => _db.into(_db.episodes).insert(row);
}
