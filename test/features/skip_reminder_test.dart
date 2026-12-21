import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:feverlog/domain/temperature.dart';
import 'package:feverlog/features/measurement/measurement_editor_screen.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a reading before a reminder asks, or says so', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final id = await db
        .into(db.profiles)
        .insert(
          ProfilesCompanion.insert(name: 'A', colorIndex: 0, createdAtMs: 0),
        );
    final soon = DateTime.now().add(const Duration(minutes: 30));
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final settings = container.read(settingsRepositoryProvider);
    await settings.setReminder(
      id,
      ReminderConfig(
        mode: ReminderMode.fixedTimes,
        times: [soon.hour * 60 + soon.minute],
      ),
    );
    final profile = await db.select(db.profiles).getSingle();
    Future<ReminderConfig> config() async =>
        (await settings.read()).reminderFor(id);

    Widget editor(BuildContext _) => MeasurementEditorScreen(
      profile: profile,
      unit: TemperatureUnit.celsius,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: FeverLogApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: editor),
                ),
                child: const Text('neu'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> measure(String value) async {
      await tester.tap(find.text('neu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, value);
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();
    }

    // First reading: asked; remind anyway and stop asking.
    await measure('38,5');
    expect(find.text('Erinnerung aussetzen?'), findsOneWidget);
    await tester.tap(find.text('Nicht mehr fragen'));
    await tester.tap(find.text('Trotzdem erinnern'));
    await tester.pumpAndSettle();
    expect(find.text('neu'), findsOneWidget);
    expect((await config()).askSkip, isFalse);
    expect((await config()).keepAtMs, isNotNull);
    final kept = (await config()).plan(
      lastMeasurement: DateTime.now(),
      now: DateTime.now(),
    );
    expect(kept.first.at.millisecondsSinceEpoch, (await config()).keepAtMs);

    // A kept reminder is not skipped by the next reading either.
    await measure('38,4');
    expect(find.textContaining('ausgesetzt'), findsNothing);

    // Another time: no question, a message with a way back.
    // Readings that already skipped it would leave nothing to tell.
    await db.delete(db.measurements).go();
    await settings.setReminder(
      id,
      (await config()).copyWith(keepAtMs: () => null),
    );
    await tester.pumpAndSettle();
    await measure('38,3');
    expect(find.text('Erinnerung aussetzen?'), findsNothing);
    expect(find.textContaining('ausgesetzt'), findsOneWidget);
    await tester.tap(find.text('Trotzdem erinnern'));
    await tester.pumpAndSettle();
    expect((await config()).keepAtMs, isNotNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
