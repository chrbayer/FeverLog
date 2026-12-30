import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/domain/medication_kind.dart';
import 'package:feverlog/features/analysis/fever_chart.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/features/medication/medication_legend.dart';
import 'package:feverlog/providers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the legend names each medication once', () {
    expect(
        medicationLegend(
            ['Ibuprofen', 'Paracetamol', 'ibuprofen ', 'Ibu 400', ' '],
            medicationInitial),
        'I\u00A0=\u00A0Ibuprofen, Ibu 400 · P\u00A0=\u00A0Paracetamol');
  });

  testWidgets('lines are explained, answer a touch and can be hidden',
      (tester) async {
    // Set CHART_DIR to look at the result, in the real font.
    final out = Platform.environment['CHART_DIR'];
    if (out != null) {
      await (FontLoader('Roboto')
            ..addFont(Future.value(ByteData.sublistView(
                File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync()))))
          .load();
    }
    Future<void> picture(String name) async {
      if (out == null) return;
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('$out/$name.png'));
    }

    tester.view.physicalSize = const Size(720, 1480);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
        closeStreamsSynchronously: true));
    addTearDown(db.close);
    final id = await db.into(db.profiles).insert(ProfilesCompanion.insert(
        name: 'Mia', colorIndex: 1, createdAtMs: 0));
    final now = DateTime.now().millisecondsSinceEpoch;
    const hour = Duration.millisecondsPerHour;
    for (final (ago, centi) in [(4, 3810), (100, 3900), (150, 3780)]) {
      await db.into(db.measurements).insert(MeasurementsCompanion.insert(
          profileId: id,
          measuredAtMs: now - ago * hour,
          centiCelsius: centi,
          site: MeasurementSite.ear,
          method: MeasurementMethod.infrared));
    }
    // Two at once far from any reading, one together with a reading.
    for (final (ago, name) in [
      (60, 'Ibuprofen'),
      (60, 'Paracetamol'),
      (100, 'Cefuroxim')
    ]) {
      await db.into(db.medications).insert(MedicationsCompanion.insert(
          profileId: id,
          takenAtMs: now - ago * hour,
          name: name,
          kind: MedicationKind.antipyretic,
          dose: const Value('5 ml')));
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const FeverLogApp(home: HomeScreen()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auswertung'));
    await tester.pumpAndSettle();

    const legend =
        'Gestrichelte Linien: C\u00A0=\u00A0Cefuroxim · '
        'I\u00A0=\u00A0Ibuprofen · P\u00A0=\u00A0Paracetamol';
    expect(find.text(legend), findsOneWidget);

    LineChartData chart() =>
        tester.widget<LineChart>(find.byType(LineChart)).data;
    // What the tooltip says when touching the line taken so long ago.
    Future<List<String>> touch(int ago) async {
      final area = tester.getRect(find.byType(LineChart));
      final x = area.left + 32 + (area.width - 32) * (1 - ago / (7 * 24));
      final finger = await tester.startGesture(Offset(x, area.center.dy));
      await tester.pumpAndSettle();
      await picture('touch-$ago');
      final data = tester.widget<LineChart>(find.byType(LineChart)).data;
      final painted = tester
          .widgetList(find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == 'LineChartLeaf'))
          .map((w) => (w as dynamic).data as LineChartData)
          .single;
      final texts = [
        for (final shown in painted.showingTooltipIndicators)
          for (final item in data.lineTouchData.touchTooltipData
              .getTooltipItems(shown.showingSpots))
            item!.text,
      ];
      await finger.up();
      await tester.pumpAndSettle();
      return texts;
    }

    final alone = await touch(60);
    expect(alone, hasLength(1));
    expect(alone.single, contains('Ibuprofen · 5 ml\n'));
    expect(alone.single, contains('Paracetamol · 5 ml\n'));
    final both = (await touch(100)).join('\n');
    expect(both, contains('39,0 °C'));
    expect(both, contains('Cefuroxim · 5 ml'));

    await tester.tap(find.text('Medikamente im Diagramm'));
    await tester.pumpAndSettle();
    await picture('hidden');
    expect(chart().extraLinesData.verticalLines, isEmpty);
    expect(chart().lineBarsData, hasLength(1));
    expect(find.text(legend), findsNothing);
    expect(await touch(60), isEmpty);
    // Only for this profile, and gone together with it.
    final container =
        ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    final settings = container.read(settingsRepositoryProvider);
    final other = await db.into(db.profiles).insert(ProfilesCompanion.insert(
        name: 'Paul', colorIndex: 2, createdAtMs: 0));
    expect((await settings.read()).medicationLinesFor(id), isFalse);
    expect((await settings.read()).medicationLinesFor(other), isTrue);
    await settings.setMedicationLines(other, false);
    expect((await settings.read()).medicationLinesHidden, {id, other});
    await container.read(profileRepositoryProvider).delete(other);
    expect((await settings.read()).medicationLinesHidden, {id});
    await tester.pumpAndSettle();

    await tester.tap(find.text('Medikamente im Diagramm'));
    await tester.pumpAndSettle();
    expect(chart().extraLinesData.verticalLines, hasLength(3));
  });
}
