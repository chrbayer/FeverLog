import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/db/app_database.dart';
import 'data/repositories/backup_repository.dart';
import 'data/repositories/episode_repository.dart';
import 'data/repositories/measurement_repository.dart';
import 'data/repositories/medication_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'domain/analysis.dart';
import 'domain/preferences.dart';
import 'platform/reminder_scheduler.dart';

/// Overridden in main() with the database that is already open.
final databaseProvider =
    Provider<AppDatabase>((ref) => throw UnimplementedError());

/// Overridden in main(); null where there are no notifications, as in tests.
final reminderSchedulerProvider = Provider<ReminderScheduler?>((ref) => null);

/// The profile whose reminder was tapped, until the home screen acts on it.
class OpenedReminder extends Notifier<int?> {
  /// From acting on a tap until its editor closes, so that one reported
  /// twice does not stack a second editor on the first.
  bool busy = false;

  @override
  int? build() => null;

  void open(int profileId) => state = profileId;
  void clear() => state = null;
}

final openedReminderProvider =
    NotifierProvider<OpenedReminder, int?>(OpenedReminder.new);

final profileRepositoryProvider =
    Provider((ref) => ProfileRepository(ref.watch(databaseProvider)));
final measurementRepositoryProvider =
    Provider((ref) => MeasurementRepository(ref.watch(databaseProvider)));
final episodeRepositoryProvider =
    Provider((ref) => EpisodeRepository(ref.watch(databaseProvider)));
final medicationRepositoryProvider =
    Provider((ref) => MedicationRepository(ref.watch(databaseProvider)));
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

final episodesProvider = StreamProvider.family<List<Episode>, int>(
    (ref, profileId) =>
        ref.watch(episodeRepositoryProvider).watchFor(profileId));

final medicationsProvider = StreamProvider.family<List<Medication>, int>(
    (ref, profileId) =>
        ref.watch(medicationRepositoryProvider).watchFor(profileId));

enum HomeTab { log, analysis, episodes }

class SelectedTab extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.log;

  void select(HomeTab tab) => state = tab;
}

final selectedTabProvider =
    NotifierProvider<SelectedTab, HomeTab>(SelectedTab.new);

class SelectedRange extends Notifier<AnalysisRange> {
  @override
  AnalysisRange build() => LastHours.week;

  void select(AnalysisRange range) => state = range;
}

final selectedRangeProvider =
    NotifierProvider<SelectedRange, AnalysisRange>(SelectedRange.new);

/// Null while readings from any time of day count.
class SelectedDayTime extends Notifier<DayTimeFilter?> {
  @override
  DayTimeFilter? build() => null;

  void select(DayTimeFilter? filter) => state = filter;
}

final selectedDayTimeProvider =
    NotifierProvider<SelectedDayTime, DayTimeFilter?>(SelectedDayTime.new);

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
