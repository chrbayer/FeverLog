import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/repositories/profile_repository.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/features/measurement/measurement_editor_screen.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  final editor = find.byType(MeasurementEditorScreen, skipOffstage: false);

  /// [opened]: a reminder was tapped before the first frame.
  Future<(ProviderContainer, int)> start(
    WidgetTester tester, {
    bool opened = false,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
        closeStreamsSynchronously: true));
    addTearDown(db.close);
    await ProfileRepository(db)
        .create(name: 'Ben', colorIndex: 0, birthDate: null);
    final id = await ProfileRepository(db)
        .create(name: 'Mia', colorIndex: 1, birthDate: null);
    final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    if (opened) container.read(openedReminderProvider.notifier).open(id);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const FeverLogApp(home: HomeScreen()),
    ));
    if (!opened) await tester.pumpAndSettle();
    return (container, id);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  for (final (what, taps) in [
    ('once', <Duration?>[null]),
    ('twice at once', <Duration?>[null, Duration.zero]),
    ('twice, a moment apart', <Duration?>[null, Duration(milliseconds: 20)]),
    ('again while measuring', <Duration?>[null, Duration(seconds: 2)]),
  ]) {
    testWidgets('a reminder tapped $what opens one editor', (tester) async {
      addTearDown(() => MeasurementEditorScreen.now = DateTime.now);
      var clock = DateTime.now();
      MeasurementEditorScreen.now = () => clock;
      final (container, id) = await start(tester);

      for (final wait in taps) {
        if (wait != null && wait > Duration.zero) {
          await tester.pump(wait);
          await tester.pump();
        }
        container.read(openedReminderProvider.notifier).open(id);
      }
      await tester.pumpAndSettle();
      expect(editor, findsOneWidget);

      // Set back by hand, the time must stay although the clock goes on.
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Vorheriger Monat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final set = DateTime(clock.year, clock.month - 1, 15, clock.hour,
          clock.minute);
      clock = clock.add(const Duration(minutes: 3));
      await tester.pump(const Duration(seconds: 2));

      await tester.enterText(find.byType(TextFormField).first, '38,4');
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(editor, findsNothing);
      final at = DateTime.fromMillisecondsSinceEpoch(
          (await db.select(db.measurements).get()).single.measuredAtMs);
      expect(DateTime(at.year, at.month, at.day, at.hour, at.minute), set);

      await close(tester);
    });
  }

  // Android reports one tap twice when it had closed the app before, and the
  // second report can come while the first is still loading.
  testWidgets('reports in a row during the start open one editor', (
    tester,
  ) async {
    final (container, id) = await start(tester, opened: true);
    for (var i = 0; i < 6; i++) {
      await tester.pump();
      container.read(openedReminderProvider.notifier).open(id);
    }
    await tester.pumpAndSettle();
    expect(editor, findsOneWidget);
    await close(tester);
  });

  testWidgets('a reminder tapped on another screen opens the editor', (
    tester,
  ) async {
    final (container, id) = await start(tester);
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    container.read(openedReminderProvider.notifier).open(id);
    await tester.pumpAndSettle();
    expect(editor, findsOneWidget);
    await close(tester);
  });
}
