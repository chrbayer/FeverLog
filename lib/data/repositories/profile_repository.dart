import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'settings_repository.dart';

class ProfileRepository {
  final AppDatabase _db;

  ProfileRepository(this._db);

  Stream<List<Profile>> watchAll() =>
      (_db.select(_db.profiles)..orderBy([(p) => OrderingTerm.asc(p.id)]))
          .watch();

  Future<int> create({
    required String name,
    required int colorIndex,
    String? birthDate,
  }) =>
      _db.into(_db.profiles).insert(ProfilesCompanion.insert(
            name: name,
            colorIndex: colorIndex,
            birthDate: Value(birthDate),
            createdAtMs: DateTime.now().millisecondsSinceEpoch,
          ));

  Future<void> update(Profile profile) =>
      _db.update(_db.profiles).replace(profile);

  /// Takes everything recorded for the profile with it.
  Future<void> delete(int id) => _db.transaction(() async {
        await (_db.delete(_db.appSettings)
              ..where((s) =>
                  s.settingKey.isIn([
                    SettingsRepository.reminderKey(id),
                    SettingsRepository.medicationLinesKey(id),
                  ])))
            .go();
        await (_db.delete(_db.profiles)..where((p) => p.id.equals(id))).go();
      });

  Future<int> measurementCount(int id) async {
    final count = _db.measurements.id.count();
    final query = _db.selectOnly(_db.measurements)
      ..addColumns([count])
      ..where(_db.measurements.profileId.equals(id));
    return (await query.getSingle()).read(count) ?? 0;
  }
}
