import 'temperature.dart';

/// From [from] to [to], both included.
class Period {
  final DateTime from;
  final DateTime to;

  const Period(this.from, this.to);

  /// What the labels on a time axis over this period show: times within a
  /// day, then date and time while dates alone would repeat, then dates.
  AxisLabel get axisLabel => switch (to.difference(from)) {
    // By the calendar: a day has 25 hours when the clocks go back.
    _ when !to.isAfter(_dayAfterFrom) => AxisLabel.time,
    <= const Duration(days: 4) => AxisLabel.dateTime,
    _ => AxisLabel.date,
  };

  DateTime get _dayAfterFrom => DateTime(from.year, from.month, from.day + 1,
      from.hour, from.minute, from.second, from.millisecond, from.microsecond);

  /// Where the time axis gets its labels: at round times by the clock, or at
  /// midnight, evenly spaced and at most [max] of them.
  List<DateTime> axisTicks(int max) {
    final minutes = to.difference(from).inMinutes;
    for (final step in const [1, 5, 10, 15, 30, 60, 120, 180, 360, 720]) {
      if (minutes ~/ step > max + 1) continue;
      final ticks = [
        for (var day = 0; !_midnight(day).isAfter(to); day++)
          for (var minute = 0; minute < 24 * 60; minute += step)
            if (_at(day, minute) case final at
                // Not the hour that is missing when the clocks go forward.
                when at.hour * 60 + at.minute == minute && _inside(at))
              at,
      ];
      if (ticks.length <= max) return ticks;
    }
    for (var step = 1; ; step++) {
      final ticks = [
        for (var day = 1; _inside(_midnight(day)); day += step) _midnight(day),
      ];
      if (ticks.length <= max) return ticks;
    }
  }

  DateTime _at(int day, int minute) => DateTime(
      from.year, from.month, from.day + day, minute ~/ 60, minute % 60);

  DateTime _midnight(int day) => _at(day, 0);

  bool _inside(DateTime at) => at.isAfter(from) && at.isBefore(to);

  bool contains(DateTime at) => !at.isBefore(from) && !at.isAfter(to);

  /// Whether the two share more than a boundary.
  bool overlaps(Period other) =>
      from.isBefore(other.to) && other.from.isBefore(to);
}

/// What the analysis looks at, as chosen; a [Period] is worked out from it.
sealed class AnalysisRange {
  const AnalysisRange();
}

enum AxisLabel { time, dateTime, date }

class LastHours extends AnalysisRange {
  final int hours;

  const LastHours(this.hours);

  static const day = LastHours(24);
  static const week = LastHours(7 * 24);
  static const month = LastHours(30 * 24);

  Period period(DateTime now) =>
      Period(now.subtract(Duration(hours: hours)), now);
}

/// Whole days, both included.
class CustomDays extends AnalysisRange {
  final DateTime first;
  final DateTime last;

  const CustomDays(this.first, this.last);

  Period get period => Period(
        DateTime(first.year, first.month, first.day),
        DateTime(last.year, last.month, last.day + 1)
            .subtract(const Duration(milliseconds: 1)),
      );
}

class EpisodeRange extends AnalysisRange {
  final int episodeId;

  const EpisodeRange(this.episodeId);
}

/// Readings from about the same time of day, whatever the date: body
/// temperature rises and falls over the day, so these compare best.
class DayTimeFilter {
  final int minuteOfDay;
  final int toleranceMinutes;

  const DayTimeFilter(this.minuteOfDay, {this.toleranceMinutes = 60});

  static const tolerances = [30, 60, 120];
  static const _minutesPerDay = 24 * 60;

  bool contains(DateTime at) => _near(at) || byOldClock(at);

  /// Whether [at] is only near this time by the clock as it was before a
  /// change to or from summer time. The body takes days to follow, and so do
  /// habits: for a week after the change the old time counts as well.
  bool byOldClock(DateTime at) {
    if (_near(at)) return false;
    final before =
        DateTime(at.year, at.month, at.day - 7, at.hour, at.minute);
    final change = before.timeZoneOffset - at.timeZoneOffset;
    if (change == Duration.zero) return false;
    // In UTC, so that this is plain arithmetic on the clock's hands.
    return _near(DateTime.utc(
            at.year, at.month, at.day, at.hour, at.minute)
        .add(change));
  }

  bool _near(DateTime at) {
    final distance = (at.hour * 60 + at.minute - minuteOfDay).abs();
    // The short way round: 23:30 and 00:30 are an hour apart.
    final around = _minutesPerDay - distance;
    return (distance < around ? distance : around) <= toleranceMinutes;
  }
}

/// Whole degrees around [centis], at least one value, and always wide enough
/// to show the fever line: a steady temperature should look steady.
({double min, double max, double step}) temperatureAxis(
    List<int> centis, TemperatureUnit unit) {
  final low = centis.reduce((a, b) => a < b ? a : b);
  final high = centis.reduce((a, b) => a > b ? a : b);
  return (
    min: centiCelsiusTo(unit, low < 3600 ? low : 3600).floorToDouble(),
    max: centiCelsiusTo(unit, high > 4000 ? high : 4000).ceilToDouble(),
    step: unit == TemperatureUnit.celsius ? 1 : 2,
  );
}

typedef FeverPoint = ({DateTime at, int centi});

/// Readings further apart say nothing about the time between them.
const maxInterpolationGap = Duration(hours: 12);

class FeverStats {
  final int count;
  final int max;
  final int min;
  final int average;

  /// Estimated: between two readings the temperature is taken to have
  /// changed evenly.
  final Duration feverTime;

  /// Whether a gap was too long to count towards [feverTime].
  final bool hasLongGap;

  const FeverStats._(
      this.count, this.max, this.min, this.average, this.feverTime,
      this.hasLongGap);

  /// [points] in order of time; null without any.
  static FeverStats? of(List<FeverPoint> points) {
    if (points.isEmpty) return null;
    var max = points.first.centi;
    var min = max;
    var sum = 0;
    var feverMs = 0.0;
    var longGap = false;
    for (final (i, point) in points.indexed) {
      if (point.centi > max) max = point.centi;
      if (point.centi < min) min = point.centi;
      sum += point.centi;
      if (i > 0) {
        feverMs += _feverMs(points[i - 1], point);
        longGap |= point.at.difference(points[i - 1].at) > maxInterpolationGap;
      }
    }
    return FeverStats._(points.length, max, min, (sum / points.length).round(),
        Duration(milliseconds: feverMs.round()), longGap);
  }

  static double _feverMs(FeverPoint a, FeverPoint b) {
    final gap = b.at.difference(a.at);
    if (gap > maxInterpolationGap) return 0;
    final ms = gap.inMilliseconds.toDouble();
    final aFever = a.centi >= feverThreshold;
    final bFever = b.centi >= feverThreshold;
    if (aFever && bFever) return ms;
    if (!aFever && !bFever) return 0;
    final high = aFever ? a.centi : b.centi;
    final low = aFever ? b.centi : a.centi;
    return ms * (high - feverThreshold) / (high - low);
  }
}
