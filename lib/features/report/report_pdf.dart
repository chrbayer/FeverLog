import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';
import '../../domain/preferences.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../medication/medication_legend.dart';

/// What the analysis shows, ready to be put on paper.
class ReportData {
  final Profile profile;
  final Period period;
  final String? episodeName;
  final DayTimeFilter? dayTime;
  final Preferences preferences;

  /// Both in order of time; at least one measurement.
  final List<Measurement> measurements;
  final List<Medication> medications;

  const ReportData({
    required this.profile,
    required this.period,
    required this.preferences,
    required this.measurements,
    required this.medications,
    this.episodeName,
    this.dayTime,
  });
}

const _margin = 40.0;
const _grey = PdfColor.fromInt(0xFF5F6368);
const _lightGrey = PdfColor.fromInt(0xFFD5D8DB);
const _primary = PdfColor.fromInt(0xFF00696E);

/// The font has no emoji and would print a black box for each.
String _printable(String text) => text
    .replaceAll(
        RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]',
            unicode: true),
        '')
    .trim();

DateTime _time(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

Future<Uint8List> buildReport(
  ReportData data, {
  required AppLocalizations l10n,
  required ByteData regularFont,
  required ByteData boldFont,
  required DateTime now,
}) {
  final preferences = data.preferences;
  final unit = preferences.unit;
  final points = <FeverPoint>[
    for (final m in data.measurements)
      (
        at: _time(m.measuredAtMs),
        centi: preferences.effective(m.centiCelsius, m.site)
      ),
  ];
  final stats = FeverStats.of(points)!;
  final hasSymptoms = data.measurements.any((m) => m.symptoms.isNotEmpty);
  final hasEstimates = data.measurements
      .any((m) => preferences.estimate(m.centiCelsius, m.site) != null);
  final birthDate = DateTime.tryParse(data.profile.birthDate ?? '');

  pw.Widget heading(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
        child: pw.Text(text,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      );

  pw.Widget table(List<String> headers, List<List<String>> rows,
          Map<int, pw.TableColumnWidth> widths) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        columnWidths: widths,
        border: const pw.TableBorder(
            horizontalInside: pw.BorderSide(color: _lightGrey, width: 0.5)),
        headerStyle:
            pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
        cellStyle: const pw.TextStyle(fontSize: 9),
        cellAlignment: pw.Alignment.topLeft,
        headerAlignment: pw.Alignment.topLeft,
        cellPadding:
            const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      );

  final document = pw.Document(
    title: l10n.reportTitle,
    creator: l10n.appTitle,
    theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(regularFont), bold: pw.Font.ttf(boldFont)),
  );
  document.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(_margin),
    // Far beyond any real report; the default of 20 would throw.
    maxPages: 1000,
    footer: (context) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(l10n.reportCreated(l10n.dateTimeText(now)),
              style: const pw.TextStyle(fontSize: 8, color: _grey)),
          pw.Text(l10n.reportPage(context.pageNumber, context.pagesCount),
              style: const pw.TextStyle(fontSize: 8, color: _grey)),
        ],
      ),
    ),
    build: (context) => [
      pw.Text(l10n.reportTitle,
          style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: _primary)),
      pw.SizedBox(height: 8),
      pw.Text(
          [
            _printable(data.profile.name),
            if (birthDate != null)
              l10n.reportBorn(l10n.dateText(birthDate)),
          ].join(', '),
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      pw.Text([
        if (data.episodeName case final name?) _printable(name),
        l10n.spanText(data.period.from, data.period.to),
      ].join(': ')),
      if (data.dayTime case final filter?)
        pw.Text('${l10n.statCount} '
            '${l10n.dayTimeAround(l10n.minuteText(filter.minuteOfDay))} '
            '(${l10n.dayTimeTolerance(filter.toleranceMinutes)})'),
      if (data.dayTime case final filter?
          when data.measurements
              .any((m) => filter.byOldClock(_time(m.measuredAtMs))))
        pw.Text(l10n.oldClockNote,
            style: const pw.TextStyle(fontSize: 8, color: _grey)),
      pw.SizedBox(height: 16),
      _chart(data, points, l10n),
      if (preferences.medicationLinesFor(data.profile.id) &&
          data.medications.isNotEmpty)
        pw.Text(
            l10n.medicationLegend(medicationLegend(
                data.medications.map((m) => _printable(m.name)), _initial)),
            style: const pw.TextStyle(fontSize: 8, color: _grey)),
      if (hasEstimates)
        pw.Text(l10n.reportEstimates,
            style: const pw.TextStyle(fontSize: 8, color: _grey)),
      pw.SizedBox(height: 12),
      pw.Wrap(
        spacing: 24,
        runSpacing: 4,
        children: [
          for (final (label, value) in [
            (l10n.statMax, l10n.temperatureText(stats.max, unit)),
            (l10n.statAverage, l10n.temperatureText(stats.average, unit)),
            (l10n.statMin, l10n.temperatureText(stats.min, unit)),
            (l10n.statCount, '${stats.count}'),
            if (data.dayTime == null)
              (
                l10n.statFeverTime(l10n.temperatureText(feverThreshold, unit)),
                l10n.durationText(stats.feverTime)
              ),
          ])
            pw.Text('$label: $value', style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
      if (data.dayTime == null && stats.hasLongGap)
        pw.Text(l10n.feverTimeGaps(maxInterpolationGap.inHours),
            style: const pw.TextStyle(fontSize: 8, color: _grey)),
      heading(l10n.statCount),
      // Separate columns would squeeze the note on a portrait page.
      table(
        [
          l10n.date,
          l10n.time,
          l10n.temperature,
          if (hasEstimates) l10n.reportEstimate,
          l10n.site,
          l10n.method,
          hasSymptoms ? l10n.reportSymptomsNote : l10n.note,
        ],
        [
          for (final m in data.measurements)
            [
              l10n.dateText(_time(m.measuredAtMs)),
              l10n.timeText(_time(m.measuredAtMs)),
              l10n.temperatureText(m.centiCelsius, unit),
              if (hasEstimates)
                switch (preferences.estimate(m.centiCelsius, m.site)) {
                  final estimate? => l10n.temperatureText(estimate, unit),
                  null => '',
                },
              l10n.siteName(m.site),
              l10n.methodName(m.method),
              [
                if (m.symptoms.isNotEmpty) l10n.symptomList(m.symptoms),
                if (m.note.isNotEmpty) _printable(m.note),
              ].join('; '),
            ],
        ],
        {
          0: const pw.FixedColumnWidth(68),
          1: const pw.FixedColumnWidth(46),
          2: const pw.FixedColumnWidth(64),
          for (var i = 3; i < (hasEstimates ? 6 : 5); i++)
            i: const pw.FixedColumnWidth(58),
          hasEstimates ? 6 : 5: const pw.FlexColumnWidth(),
        },
      ),
      if (data.medications.isNotEmpty) ...[
        heading(l10n.medications),
        table(
          [
            l10n.date,
            l10n.time,
            l10n.medication,
            l10n.dose,
            l10n.kind,
            l10n.note
          ],
          [
            for (final m in data.medications)
              [
                l10n.dateText(_time(m.takenAtMs)),
                l10n.timeText(_time(m.takenAtMs)),
                _printable(m.name),
                _printable(m.dose),
                l10n.kindName(m.kind),
                _printable(m.note),
              ],
          ],
          const {
            0: pw.FixedColumnWidth(68),
            1: pw.FixedColumnWidth(46),
            2: pw.FlexColumnWidth(3),
            3: pw.FlexColumnWidth(2),
            4: pw.FixedColumnWidth(70),
            5: pw.FlexColumnWidth(3),
          },
        ),
      ],
      pw.SizedBox(height: 16),
      pw.Text(l10n.reportDisclaimer,
          style: const pw.TextStyle(fontSize: 8, color: _grey)),
    ],
  ));
  return document.save();
}

String _initial(String name) {
  final text = _printable(name);
  return text.isEmpty
      ? ''
      : String.fromCharCode(text.runes.first).toUpperCase();
}

/// The same picture as on the screen, in PDF's bottom-up coordinates.
pw.Widget _chart(
    ReportData data, List<FeverPoint> points, AppLocalizations l10n) {
  const width = 515.0; // A4 without the margins
  const left = 28.0;
  const bottom = 16.0;
  const top = 12.0;
  const plotWidth = width - left - 6;
  const plotHeight = 180.0;
  const height = plotHeight + bottom + top;
  final lines = data.preferences.medicationLinesFor(data.profile.id)
      ? data.medications
      : const <Medication>[];
  final unit = data.preferences.unit;
  final axis = temperatureAxis([for (final p in points) p.centi], unit);
  final totalMs = data.period.to.difference(data.period.from).inMilliseconds;
  double x(DateTime at) =>
      left + plotWidth * at.difference(data.period.from).inMilliseconds / totalMs;
  double yOf(double value) =>
      bottom + plotHeight * (value - axis.min) / (axis.max - axis.min);
  double y(int centi) => yOf(centiCelsiusTo(unit, centi));
  final ticks = [
    for (var t = axis.min; t <= axis.max; t += axis.step) t,
  ];
  final format = switch (data.period.axisLabel) {
    AxisLabel.time => DateFormat.Hm(l10n.localeName),
    AxisLabel.dateTime => DateFormat.Md(l10n.localeName).add_Hm(),
    AxisLabel.date => DateFormat.Md(l10n.localeName),
  };
  const small = pw.TextStyle(fontSize: 8, color: _grey);

  return pw.SizedBox(
    width: width,
    height: height,
    child: pw.Stack(children: [
      pw.CustomPaint(
        size: const PdfPoint(width, height),
        painter: (canvas, _) {
          canvas.setLineWidth(0.5);
          canvas.setStrokeColor(_lightGrey);
          for (final tick in ticks) {
            canvas.drawLine(left, yOf(tick), left + plotWidth, yOf(tick));
          }
          canvas.strokePath();

          canvas.setStrokeColor(
              PdfColor.fromInt(levelColor(FeverLevel.fever).toARGB32()));
          canvas.drawLine(left, y(feverThreshold), left + plotWidth,
              y(feverThreshold));
          canvas.strokePath();

          canvas.setStrokeColor(_grey);
          canvas.setLineDashPattern([3, 3]);
          for (final m in lines) {
            final mx = x(_time(m.takenAtMs));
            canvas.drawLine(mx, bottom, mx, bottom + plotHeight);
          }
          canvas.strokePath();
          canvas.setLineDashPattern();

          canvas.setStrokeColor(_primary);
          canvas.setLineWidth(1.5);
          canvas.setLineJoin(PdfLineJoin.round);
          for (final (i, p) in points.indexed) {
            i == 0
                ? canvas.moveTo(x(p.at), y(p.centi))
                : canvas.lineTo(x(p.at), y(p.centi));
          }
          canvas.strokePath();
          for (final p in points) {
            canvas.setFillColor(PdfColor.fromInt(
                levelColor(FeverLevel.of(p.centi)).toARGB32()));
            canvas.drawEllipse(x(p.at), y(p.centi), 2.5, 2.5);
            canvas.fillPath();
          }
        },
      ),
      for (final tick in ticks)
        pw.Positioned(
            left: 0,
            bottom: yOf(tick) - 4,
            child: pw.Text('${tick.round()}°', style: small)),
      for (final at in data.period.axisTicks(7))
        // None that the edge of the page would cut off.
        if (x(at) + 26 <= width)
        pw.Positioned(
          left: x(at) - 30,
          bottom: 0,
          child: pw.SizedBox(
            width: 60,
            child: pw.Text(
                format.format(at),
                textAlign: pw.TextAlign.center,
                style: small),
          ),
        ),
      for (final m in lines)
        pw.Positioned(
          left: x(_time(m.takenAtMs)) - 10,
          bottom: bottom + plotHeight + 1,
          child: pw.SizedBox(
            width: 20,
            child: pw.Text(
                _initial(m.name),
                textAlign: pw.TextAlign.center,
                style: small),
          ),
        ),
    ]),
  );
}
