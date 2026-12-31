import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/db/open_database.dart';
import 'features/home/home_screen.dart';
import 'features/settings/resume_restore.dart';
import 'features/startup/startup_error_screen.dart';
import 'platform/reminder_scheduler.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppDatabase db;
  try {
    db = await openAppDatabase();
  } catch (error) {
    runApp(FeverLogApp(home: StartupErrorScreen(error: error)));
    return;
  }
  late final ProviderContainer container;
  final reminders = ReminderScheduler(db,
      onOpened: (id) =>
          container.read(openedReminderProvider.notifier).open(id));
  container = ProviderContainer(overrides: [
    databaseProvider.overrideWithValue(db),
    reminderSchedulerProvider.overrideWithValue(reminders),
  ]);
  runApp(UncontrolledProviderScope(
    container: container,
    child: const FeverLogApp(home: ResumeRestore(child: HomeScreen())),
  ));
  // After the first frame is on its way: reminders never hold up the app.
  try {
    await reminders.start();
  } catch (error, stack) {
    debugPrint('Reminders unavailable: $error\n$stack');
  }
}
