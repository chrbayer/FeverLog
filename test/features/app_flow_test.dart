import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/analysis.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:feverlog/features/analysis/fever_chart.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/features/settings/backup_dialogs.dart';
import 'package:feverlog/features/measurement/measurement_editor_screen.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // 1.5 and not 2: the test font is about twice as wide as Roboto.
  for (final (language, scale) in [('de', 1.0), ('en', 1.0), ('de', 1.5)]) {
    testWidgets('first profile, measure, edit, delete, undo ($language, $scale)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
          closeStreamsSynchronously: true));
      addTearDown(db.close);

      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const FeverLogApp(home: HomeScreen()),
      ));
      await tester.pumpAndSettle();

      final de = language == 'de';
      final save = find.text(de ? 'Speichern' : 'Save');
      await tester.enterText(find.byType(TextFormField), 'Mia');
      await tester.scrollUntilVisible(save, 200,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Mia'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(await db.select(db.measurements).get(), isEmpty,
          reason: 'an empty temperature must not be saved');
      await tester.enterText(find.byType(TextFormField).first, '385');
      final chills = find.text(de ? 'Schüttelfrost' : 'Chills');
      await tester.scrollUntilVisible(chills, 200,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(chills);
      await tester.pumpAndSettle();
      await tester.tap(chills);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final shown = de ? '38,5 °C' : '38.5 °C';
      expect(find.text(shown), findsNWidgets(2));
      final row = (await db.select(db.measurements).get()).single;
      expect((row.centiCelsius, row.symptoms), (3850, 'chills'));
      expect(find.textContaining(de ? 'Schüttelfrost' : 'Chills'),
          findsOneWidget);

      await tester.ensureVisible(find.byIcon(Icons.thermostat));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.thermostat));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(chills, 200,
          scrollable: find.byType(Scrollable).first);
      expect(
          tester.widget<FilterChip>(find.widgetWithText(FilterChip,
                  de ? 'Schüttelfrost' : 'Chills')).selected,
          isTrue);
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect(await db.select(db.measurements).get(), isEmpty);
      await tester.tap(find.text(de ? 'Rückgängig' : 'Undo'));
      await tester.pumpAndSettle();
      expect(await db.select(db.measurements).get(), [row]);

      // A medication, and an episode that starts now.
      await tester.tap(find.byType(FloatingActionButton).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ibuprofen'));
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect((await db.select(db.medications).get()).single.name, 'Ibuprofen');

      await tester.tap(find.text(de ? 'Episoden' : 'Episodes'));
      await tester.pumpAndSettle();
      for (final (name, count) in [('Grippe', 1), ('Husten', 1)]) {
        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), name);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(await db.select(db.episodes).get(), hasLength(count),
            reason: 'a second running episode would overlap');
      }
      expect(find.textContaining(de ? 'Überschneidet' : 'Overlaps'),
          findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text(de ? 'Auswertung' : 'Analysis'));
      await tester.pumpAndSettle();
      expect(find.byType(FeverChart), findsOneWidget);

      // The dialog proposes the current time, when the reading was taken.
      await tester.tap(find.text(de ? 'Uhrzeit …' : 'Time of day…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(FeverChart), findsOneWidget);
      expect(find.text('± 60 min'), findsOneWidget);
      final container =
          ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
      final now = DateTime.now();
      container.read(selectedDayTimeProvider.notifier).select(DayTimeFilter(
          (now.hour * 60 + now.minute + 12 * 60) % (24 * 60)));
      await tester.pumpAndSettle();
      expect(find.byType(FeverChart), findsNothing);
      await tester.tap(find.byTooltip(de ? 'Entfernen' : 'Remove'));
      await tester.pumpAndSettle();
      expect(find.byType(FeverChart), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.notifications_none));
      await tester.pumpAndSettle();
      for (final mode in [ReminderMode.interval, ReminderMode.fixedTimes]) {
        await tester.tap(find.byWidgetPredicate(
            (w) => w is RadioListTile<ReminderMode> && w.value == mode));
        await tester.pumpAndSettle();
        expect(container.read(preferencesProvider).value!.reminderFor(1).mode,
            mode);
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.notifications_active), findsOneWidget);

      // As if the reminder had been tapped.
      container.read(openedReminderProvider.notifier).open(1);
      await tester.pumpAndSettle();
      expect(find.text(de ? 'Neue Messung' : 'New reading'), findsOneWidget);
      // Tapped again while measuring: no second editor underneath.
      container.read(openedReminderProvider.notifier).open(1);
      await tester.pumpAndSettle();
      expect(find.byType(MeasurementEditorScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(MeasurementEditorScreen), findsNothing);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      // Also while another screen covers the home screen.
      container.read(openedReminderProvider.notifier).open(1);
      await tester.pumpAndSettle();
      expect(find.text(de ? 'Neue Messung' : 'New reading'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
          find.byIcon(Icons.upload_file_outlined), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.byIcon(Icons.upload_file_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.upload_file_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(Switch)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PasswordField).first, 'lang genug');
      await tester.enterText(find.byType(PasswordField).last, 'vertippt!');
      await tester.tap(find.text(de ? 'Erstellen' : 'Create'));
      await tester.pumpAndSettle();
      expect(find.text(de ? 'Die Passwörter sind verschieden'
          : 'The passwords differ'), findsOneWidget);
      await tester.tap(find.text(de ? 'Abbrechen' : 'Cancel'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
          find.byIcon(Icons.settings_backup_restore), 200,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
}
