import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/analysis.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/domain/medication_kind.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:feverlog/domain/symptom.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/l10n/app_localizations.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Writes the store screenshots straight out of the app, in German and
/// English, into `fastlane/metadata/android/<lang>/images/phoneScreenshots/`,
/// where F-Droid picks them up.
///
/// Not under `test/`: a golden to renew after every change of colour would
/// be a tax on every change for no gain in correctness.
///
/// ```bash
/// flutter test tool/screenshots_test.dart --update-goldens
/// ```
void main() {
  setUpAll(() async {
    // A widget test brings neither the text font nor the icon font.
    final fonts =
        '${Platform.environment['FLUTTER_ROOT'] ?? _flutterRoot()}'
        '/bin/cache/artifacts/material_fonts';
    Future<ByteData> font(String name) async =>
        ByteData.sublistView(File('$fonts/$name').readAsBytesSync());
    await (FontLoader('Roboto')
          ..addFont(font('Roboto-Regular.ttf'))
          ..addFont(font('Roboto-Medium.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(font('MaterialIcons-Regular.otf'))).load();
  });

  for (final (lang, folder) in [('de', 'de-DE'), ('en', 'en-US')]) {
    testWidgets(folder, (t) async {
      final l = lookupAppLocalizations(Locale(lang));
      t.view.physicalSize = const Size(1080, 2220);
      t.view.devicePixelRatio = 3;
      t.platformDispatcher.localesTestValue = [Locale(lang)];
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);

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
            ProfilesCompanion.insert(
              name: lang == 'de' ? 'Mia' : 'Emma',
              colorIndex: 1,
              createdAtMs: 0,
            ),
          );
      await db
          .into(db.profiles)
          .insert(
            ProfilesCompanion.insert(
              name: lang == 'de' ? 'Paul' : 'Noah',
              colorIndex: 3,
              createdAtMs: 0,
            ),
          );
      const hour = 3600000;
      final now = DateTime.now().millisecondsSinceEpoch;
      final readings = [3880, 3780, 3790, 3920, 3960, 3880, 3840, 3930, 3810];
      for (final (i, centi) in readings.indexed) {
        await db
            .into(db.measurements)
            .insert(
              MeasurementsCompanion.insert(
                profileId: id,
                measuredAtMs: now - i * 7 * hour,
                centiCelsius: centi,
                site: MeasurementSite.ear,
                method: MeasurementMethod.infrared,
                symptoms: Value(
                  centi >= 3850
                      ? Symptom.encode({Symptom.chills, Symptom.headache})
                      : '',
                ),
              ),
            );
      }
      // Two weeks of a slow fever that rises every evening: what the
      // time-of-day filter is for.
      final today = DateTime.now();
      for (var day = 3; day <= 29; day++) {
        final date = DateTime(today.year, today.month, today.day - day);
        for (final (hourOfDay, minute, centi) in [
          (7, 20, 3690 + (day * 7) % 30),
          (21, 50 + day % 3 * 5, 3790 + (day * 13) % 50),
        ]) {
          await db
              .into(db.measurements)
              .insert(
                MeasurementsCompanion.insert(
                  profileId: id,
                  measuredAtMs: date
                      .add(Duration(hours: hourOfDay, minutes: minute % 60))
                      .millisecondsSinceEpoch,
                  centiCelsius: centi,
                  site: MeasurementSite.ear,
                  method: MeasurementMethod.infrared,
                ),
              );
        }
      }
      for (final i in [3, 20, 34]) {
        await db
            .into(db.medications)
            .insert(
              MedicationsCompanion.insert(
                profileId: id,
                takenAtMs: now - i * hour,
                name: i == 20 ? 'Paracetamol' : 'Ibuprofen',
                kind: MedicationKind.antipyretic,
                dose: const Value('5 ml'),
              ),
            );
      }
      await db
          .into(db.episodes)
          .insert(
            EpisodesCompanion.insert(
              profileId: id,
              name: lang == 'de' ? 'Grippe' : 'Flu',
              startedAtMs: now - 60 * hour,
            ),
          );
      await db
          .into(db.episodes)
          .insert(
            EpisodesCompanion.insert(
              profileId: id,
              name: lang == 'de' ? 'Erkältung' : 'Cold',
              startedAtMs: now - 26 * 24 * hour,
              endedAtMs: Value(now - 21 * 24 * hour),
            ),
          );

      await t.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const FeverLogApp(home: HomeScreen()),
        ),
      );
      await t.pumpAndSettle();
      final container = ProviderScope.containerOf(
        t.element(find.byType(HomeScreen)),
      );
      await container
          .read(settingsRepositoryProvider)
          .setReminder(
            id,
            const ReminderConfig(
              mode: ReminderMode.fixedTimes,
              times: [8 * 60, 22 * 60],
            ),
          );
      await t.pumpAndSettle();

      Future<void> shot(int n) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../fastlane/metadata/android/$folder/images/'
          'phoneScreenshots/$n.png',
        ),
      );

      await shot(1);

      await t.tap(find.byType(FloatingActionButton).last);
      await t.pumpAndSettle();
      await t.enterText(
        find.byType(TextFormField).first,
        lang == 'de' ? '38,9' : '38.9',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await t.tap(find.text(l.symptomChills));
      await t.tap(find.text(l.symptomFatigue));
      await t.pumpAndSettle();
      await shot(2);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();

      await t.tap(find.text(l.tabAnalysis));
      container.read(selectedRangeProvider.notifier).select(LastHours.month);
      container
          .read(selectedDayTimeProvider.notifier)
          .select(const DayTimeFilter(22 * 60));
      await t.pumpAndSettle();
      await shot(3);
      container.read(selectedDayTimeProvider.notifier).select(null);

      await t.tap(find.text(l.tabEpisodes));
      await t.pumpAndSettle();
      await shot(5);
      await t.tap(find.text(lang == 'de' ? 'Grippe' : 'Flu'));
      await t.pumpAndSettle();
      await shot(4);

      await t.tap(find.byIcon(Icons.notifications_active));
      await t.pumpAndSettle();
      await shot(6);

      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
    });
  }
}

String _flutterRoot() =>
    File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
