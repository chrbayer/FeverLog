import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/temperature.dart';
import 'package:feverlog/features/measurement/measurement_editor_screen.dart';
import 'package:feverlog/l10n/l10n.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  late Profile profile;
  late DateTime time;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
        closeStreamsSynchronously: true));
    final id = await db.into(db.profiles).insert(
        ProfilesCompanion.insert(name: 'A', colorIndex: 0, createdAtMs: 0));
    profile = (await db.select(db.profiles).get()).single;
    expect(profile.id, id);
  });
  tearDown(() {
    MeasurementEditorScreen.now = DateTime.now;
    return db.close();
  });

  Future<BuildContext> open(WidgetTester tester) async {
    time = DateTime(2026, 12, 20, 10, 0, 30);
    MeasurementEditorScreen.now = () => time;
    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: FeverLogApp(
        home: MeasurementEditorScreen(
            profile: profile, unit: TemperatureUnit.celsius),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '38,4');
    return tester.element(find.byType(MeasurementEditorScreen));
  }

  Future<int> saved(WidgetTester tester) async {
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    return (await db.select(db.measurements).get()).single.measuredAtMs;
  }

  testWidgets('a new reading follows the clock until saved', (tester) async {
    final context = await open(tester);
    final start = time;
    time = time.add(const Duration(minutes: 3));
    await tester.pump(const Duration(seconds: 1));
    final later = time;
    expect(find.text(context.l10n.timeText(later)), findsOneWidget);
    expect(find.text(context.l10n.timeText(start)), findsNothing);
    expect(await saved(tester), later.millisecondsSinceEpoch);
  });

  testWidgets('a time set by hand stays', (tester) async {
    final context = await open(tester);
    final start = time;
    await tester.tap(find.byIcon(Icons.schedule));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    time = time.add(const Duration(minutes: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(context.l10n.timeText(start)), findsOneWidget);
    final at = DateTime.fromMillisecondsSinceEpoch(await saved(tester));
    expect((at.hour, at.minute), (start.hour, start.minute));
  });
}
