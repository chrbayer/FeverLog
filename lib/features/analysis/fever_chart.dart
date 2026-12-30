import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// The letter at the line of a medication.
String medicationInitial(String name) =>
    name.trim().characters.take(1).toString().toUpperCase();

/// Temperature over [period]; medications are dashed vertical lines. The x
/// axis counts minutes from the start of the period; its labels are placed
/// here, because the chart only knows even steps from the start.
class FeverChart extends StatelessWidget {
  final Period period;

  /// In order of time, at least one.
  final List<FeverPoint> points;
  final List<Medication> medications;
  final TemperatureUnit unit;

  const FeverChart({
    super.key,
    required this.period,
    required this.points,
    required this.medications,
    required this.unit,
  });

  double _x(DateTime at) =>
      at.difference(period.from).inMilliseconds / Duration.millisecondsPerMinute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final labels = Theme.of(context).textTheme.labelSmall;
    double y(int centi) => centiCelsiusTo(unit, centi);

    final values = [for (final p in points) p.centi];
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final axis = temperatureAxis(values, unit);
    final maxX = _x(period.to);
    double takenX(Medication m) =>
        _x(DateTime.fromMillisecondsSinceEpoch(m.takenAtMs));
    // One touch names all whose lines cannot be told apart.
    String takenAround(double x) => [
          for (final m in medications)
            if ((takenX(m) - x).abs() <= maxX / 100)
              '${[m.name, if (m.dose.isNotEmpty) m.dose].join(' · ')}\n'
                  '${l10n.dateTimeText(DateTime.fromMillisecondsSinceEpoch(m.takenAtMs))}',
        ].join('\n');
    final scaler = MediaQuery.textScalerOf(context);
    final left = scaler.scale(32);
    final labelWidth =
        scaler.scale(period.axisLabel == AxisLabel.dateTime ? 76 : 40);
    final axisFormat = switch (period.axisLabel) {
      AxisLabel.time => DateFormat.Hm(l10n.localeName),
      AxisLabel.dateTime => DateFormat.Md(l10n.localeName).add_Hm(),
      AxisLabel.date => DateFormat.Md(l10n.localeName),
    };

    return Semantics(
      label: l10n.chartLabel(points.length, l10n.temperatureText(low, unit),
          l10n.temperatureText(high, unit)),
      child: ExcludeSemantics(
        child: Column(children: [
          Expanded(child: LineChart(LineChartData(
          minX: 0,
          maxX: maxX,
          minY: axis.min,
          maxY: axis.max,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: axis.step,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: left,
                interval: axis.step,
                maxIncluded: unit == TemperatureUnit.celsius,
                getTitlesWidget: (value, _) =>
                    Text('${value.round()}°', style: labels),
              ),
            ),
            bottomTitles: const AxisTitles(),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                  y: y(feverThreshold),
                  color: levelColor(FeverLevel.fever),
                  strokeWidth: 1),
            ],
            verticalLines: [
              for (final m in medications)
                VerticalLine(
                  x: takenX(m),
                  color: colors.tertiary,
                  strokeWidth: 1.5,
                  dashArray: const [4, 4],
                  label: VerticalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    padding: const EdgeInsets.only(left: 2),
                    style: labels?.copyWith(color: colors.tertiary),
                    labelResolver: (_) => medicationInitial(m.name),
                  ),
                ),
            ],
          ),
          lineTouchData: LineTouchData(
            // The medication's own line is there already.
            getTouchedSpotIndicator: (bar, indexes) => bar.barWidth == 0
                ? [for (final _ in indexes) null]
                : defaultTouchedIndicators(bar, indexes),
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              maxContentWidth: 200,
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    spot.barIndex == 1
                        ? takenAround(spot.x)
                        : '${l10n.temperatureText(points[spot.spotIndex].centi, unit)}\n'
                            '${l10n.dateTimeText(points[spot.spotIndex].at)}',
                    TextStyle(color: colors.onInverseSurface),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final p in points) FlSpot(_x(p.at), y(p.centi))],
              color: colors.primary,
              barWidth: 2.5,
              dotData: FlDotData(
                getDotPainter: (_, _, _, index) => FlDotCirclePainter(
                  radius: 4.5,
                  color: levelColor(FeverLevel.of(points[index].centi)),
                  strokeWidth: 1.5,
                  strokeColor: colors.surface,
                ),
              ),
            ),
            // Invisible: the chart answers touches only near points.
            if (medications.isNotEmpty)
              LineChartBarData(
                spots: [for (final m in medications) FlSpot(takenX(m), axis.max)],
                color: Colors.transparent,
                barWidth: 0,
                dotData: const FlDotData(show: false),
              ),
          ],
        ))),
          SizedBox(
            height: scaler.scale(24),
            child: LayoutBuilder(builder: (context, size) {
              final plot = size.maxWidth - left;
              final ticks =
                  period.axisTicks((plot / labelWidth).floor().clamp(1, 8));
              return Stack(clipBehavior: Clip.none, children: [
                for (final at in ticks)
                  // The screen leaves 16 beside the chart; no label is cut.
                  if (plot * _x(at) / maxX + labelWidth / 2 <= plot + 12)
                  Positioned(
                    top: 6,
                    left: left + plot * _x(at) / maxX - labelWidth / 2,
                    width: labelWidth,
                    child: Text(axisFormat.format(at),
                        style: labels,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center),
                  ),
              ]);
            }),
          ),
        ]),
      ),
    );
  }
}
