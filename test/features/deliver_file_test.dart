import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/analysis.dart';
import 'package:feverlog/domain/temperature.dart';
import 'package:feverlog/features/analysis/fever_chart.dart';
import 'package:feverlog/features/common/deliver_file.dart';
import 'package:feverlog/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    );

void main() {
  testWidgets('a file can be saved without any other app', (tester) async {
    final calls = <MethodCall>[];
    bool? answer = true;
    const channel = MethodChannel('com.chrbayer.feverlog/system');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      calls.add(call);
      return answer;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    bool? done;
    await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(
            onPressed: () async => done = await deliverFile(context,
                'a.json', 'application/json', Uint8List.fromList([1, 2]), isBackup: true),
            child: const Text('go')))));

    Future<void> save() async {
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Share …'), findsOneWidget);
      expect(find.textContaining('cannot check'), findsOneWidget);
      await tester.tap(find.text('Save to file'));
      await tester.pumpAndSettle();
    }

    await save();
    expect(done, isTrue);
    expect(calls.single.method, 'saveDocument');
    expect(calls.single.arguments,
        {'name': 'a.json', 'mimeType': 'application/json', 'bytes': [1, 2]});
    expect(find.text('File saved and checked'), findsOneWidget);

    // Leaving the file picker is no backup.
    answer = null;
    await save();
    expect(done, isFalse);

    // Nor is a file that does not read back as it was written.
    answer = false;
    await save();
    expect(done, isFalse);
    ScaffoldMessenger.of(tester.element(find.text('go')))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be checked'), findsOneWidget);

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(done, isFalse);
    expect(calls.length, 3);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the days below the chart come evenly ($scale)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final now = DateTime(2026, 12, 28, 17, 40);
      await tester.pumpWidget(_app(SizedBox(
        height: 260,
        child: FeverChart(
          period: LastHours.week.period(now),
          points: [
            (at: DateTime(2026, 12, 23, 8), centi: 3850),
            (at: DateTime(2026, 12, 27, 8), centi: 3700),
          ],
          medications: const <Medication>[],
          unit: TemperatureUnit.celsius,
        ),
      )));
      await tester.pumpAndSettle();
      final days = [
        for (var day = 22; day <= 28; day++)
          if (find.text('12/$day').evaluate().isNotEmpty) day
      ];
      expect(days.length, greaterThan(1));
      expect({for (var i = 1; i < days.length; i++) days[i] - days[i - 1]},
          hasLength(1));
      for (var i = 1; i < days.length; i++) {
        expect(
            tester.getRect(find.text('12/${days[i - 1]}')).right,
            lessThanOrEqualTo(
                tester.getRect(find.text('12/${days[i]}')).left));
      }
    });
  }
}
