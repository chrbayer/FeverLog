import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/repositories/settings_repository.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/features/measurement/measurement_editor_screen.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a missed reading shows for every profile until dealt with',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
        closeStreamsSynchronously: true));
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final now = DateTime.now();
    for (final name in ['Mia', 'Tom']) {
      final id = await db.into(db.profiles).insert(ProfilesCompanion.insert(
          name: name, colorIndex: 0, createdAtMs: 0));
      await db.into(db.measurements).insert(MeasurementsCompanion.insert(
          profileId: id,
          measuredAtMs: now
              .subtract(const Duration(hours: 2))
              .millisecondsSinceEpoch,
          centiCelsius: 3850,
          site: MeasurementSite.ear,
          method: MeasurementMethod.infrared));
      await settings.setReminder(id,
          const ReminderConfig(mode: ReminderMode.interval, intervalHours: 1));
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const FeverLogApp(home: HomeScreen()),
    ));
    await tester.pumpAndSettle();
    final cards = find.textContaining('Messung fällig seit');
    expect(cards, findsNWidgets(2));

    await tester.tap(find.byTooltip('Hinweis ausblenden').first);
    await tester.pumpAndSettle();
    expect(cards, findsOneWidget);

    // Tom's, although Mia is shown.
    await tester.tap(cards);
    await tester.pumpAndSettle();
    expect(find.byType(MeasurementEditorScreen), findsOneWidget);
    expect(find.text('Tom'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '380');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(cards, findsNothing);
    expect(await db.select(db.measurements).get(), hasLength(3));
    expect(tester.takeException(), isNull);
  });
}
