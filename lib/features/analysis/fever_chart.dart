import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Temperature over [period]; medications are dashed vertical lines. The x
/// axis counts minutes from the start of the period.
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
    // Whole degrees, and always wide enough to show the fever line: a steady
    // temperature should look steady.
    final minY = y(low < 3600 ? low : 3600).floorToDouble();
    final maxY = y(high > 4000 ? high : 4000).ceilToDouble();
    final maxX = _x(period.to);
    final short = period.to.difference(period.from) <= const Duration(hours: 48);
    final axisFormat =
        short ? DateFormat.Hm(l10n.localeName) : DateFormat.Md(l10n.localeName);

    return Semantics(
      label: l10n.chartLabel(points.length, l10n.temperatureText(low, unit),
          l10n.temperatureText(high, unit)),
      child: ExcludeSemantics(
        child: LineChart(LineChartData(
          minX: 0,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: unit == TemperatureUnit.celsius ? 1 : 2,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: MediaQuery.textScalerOf(context).scale(32),
                interval: unit == TemperatureUnit.celsius ? 1 : 2,
                maxIncluded: unit == TemperatureUnit.celsius,
                getTitlesWidget: (value, _) =>
                    Text('${value.round()}°', style: labels),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: MediaQuery.textScalerOf(context).scale(24),
                interval: maxX / 4,
                minIncluded: false,
                maxIncluded: false,
                getTitlesWidget: (value, _) => Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    axisFormat.format(period.from
                        .add(Duration(minutes: value.round()))),
                    style: labels,
                  ),
                ),
              ),
            ),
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
                  x: _x(DateTime.fromMillisecondsSinceEpoch(m.takenAtMs)),
                  color: colors.tertiary,
                  strokeWidth: 1.5,
                  dashArray: const [4, 4],
                  label: VerticalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    padding: const EdgeInsets.only(left: 2),
                    style: labels?.copyWith(color: colors.tertiary),
                    labelResolver: (_) => m.name.characters.first.toUpperCase(),
                  ),
                ),
            ],
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              maxContentWidth: 200,
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    '${l10n.temperatureText(points[spot.spotIndex].centi, unit)}\n'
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
          ],
        )),
      ),
    );
  }
}
