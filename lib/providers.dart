import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/db/app_database.dart';
import 'data/repositories/backup_repository.dart';
import 'data/repositories/measurement_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'domain/preferences.dart';

/// Overridden in main() with the database that is already open.
final databaseProvider =
    Provider<AppDatabase>((ref) => throw UnimplementedError());

final profileRepositoryProvider =
    Provider((ref) => ProfileRepository(ref.watch(databaseProvider)));
final measurementRepositoryProvider =
    Provider((ref) => MeasurementRepository(ref.watch(databaseProvider)));
final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));
final backupRepositoryProvider =
    Provider((ref) => BackupRepository(ref.watch(databaseProvider)));

final profilesProvider = StreamProvider<List<Profile>>(
    (ref) => ref.watch(profileRepositoryProvider).watchAll());

final preferencesProvider = StreamProvider<Preferences>(
    (ref) => ref.watch(settingsRepositoryProvider).watch());

final measurementsProvider = StreamProvider.family<List<Measurement>, int>(
    (ref, profileId) =>
        ref.watch(measurementRepositoryProvider).watchFor(profileId));

/// The profile picked since the app started; null means the default one.
class SelectedProfile extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}

final selectedProfileProvider =
    NotifierProvider<SelectedProfile, int?>(SelectedProfile.new);

/// Selected, else default, else the first; null only without any profile.
final activeProfileProvider = Provider<Profile?>((ref) {
  final profiles = ref.watch(profilesProvider).value ?? const <Profile>[];
  final byId = {for (final p in profiles) p.id: p};
  return byId[ref.watch(selectedProfileProvider)] ??
      byId[ref.watch(preferencesProvider).value?.defaultProfileId] ??
      profiles.firstOrNull;
});
