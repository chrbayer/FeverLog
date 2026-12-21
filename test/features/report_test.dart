import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/domain/analysis.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/domain/medication_kind.dart';
import 'package:feverlog/domain/preferences.dart';
import 'package:feverlog/features/report/report_pdf.dart';
import 'package:feverlog/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

ByteData _font(String name) =>
    ByteData.sublistView(File('assets/fonts/$name').readAsBytesSync());

void main() {
  setUpAll(() => initializeDateFormatting());

  final start = DateTime(2026, 12, 17, 8);

  Future<Uint8List> build(int count,
          {String language = 'de',
          bool correction = true,
          DayTimeFilter? dayTime}) =>
      buildReport(
        ReportData(
          profile: const Profile(
              id: 1,
              name: 'Zoë Beispiel-Müller',
              colorIndex: 0,
              birthDate: '2020-02-29',
              createdAtMs: 0),
          period: Period(start, start.add(Duration(hours: 7 * count))),
          episodeName: 'Grippe',
          dayTime: dayTime,
          preferences: Preferences(correctionEnabled: correction),
          measurements: [
            for (var i = 0; i < count; i++)
              Measurement(
                id: i,
                profileId: 1,
                measuredAtMs:
                    start.add(Duration(hours: 7 * i)).millisecondsSinceEpoch,
                centiCelsius: 3700 + (i * 67) % 260,
                site: i.isEven ? MeasurementSite.ear : MeasurementSite.armpit,
                method: MeasurementMethod.infrared,
                // No glyph for the emoji: must not stop the report.
                note: i == 2 ? 'nach dem Schlafen – „schwitzt“ 🤒' : '',
                symptoms: i % 3 == 0 ? 'chills,headache' : '',
              ),
          ],
          medications: [
            for (var i = 0; i < count ~/ 4; i++)
              Medication(
                id: i,
                profileId: 1,
                takenAtMs: start
                    .add(Duration(hours: 28 * i + 3))
                    .millisecondsSinceEpoch,
                name: i.isEven ? 'Ibuprofen' : 'Paracetamol',
                kind: MedicationKind.antipyretic,
                dose: '5 ml',
                note: '',
              ),
          ],
        ),
        l10n: lookupAppLocalizations(Locale(language)),
        regularFont: _font('Roboto-Regular.ttf'),
        boldFont: _font('Roboto-Bold.ttf'),
        now: DateTime(2026, 12, 20, 21),
      );

  test('reports of any length, in both languages', () async {
    final out = Platform.environment['REPORT_DIR'];
    for (final (name, bytes) in [
      ('typical', await build(11)),
      ('single', await build(1, correction: false)),
      ('english', await build(5, language: 'en')),
      ('filtered',
          await build(8, dayTime: const DayTimeFilter(22 * 60))),
      ('long', await build(1500)),
    ]) {
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-', reason: name);
      if (out != null) File('$out/$name.pdf').writeAsBytesSync(bytes);
    }
  });
}
