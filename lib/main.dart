import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/db/open_database.dart';
import 'features/home/home_screen.dart';
import 'features/startup/startup_error_screen.dart';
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
  runApp(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const FeverLogApp(home: HomeScreen()),
  ));
}
