import 'package:feverlog/domain/analysis.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Summer time in the zone the tests run in; 2027 it starts on 28 March and
/// ends on 31 October in Germany. Run with TZ=Europe/Berlin elsewhere.
void main() {
  final berlin =
      DateTime(2027, 3, 28, 2, 30).hour == 3 &&
      DateTime(2027, 11).difference(DateTime(2027, 10, 31)).inHours == 25;
  final skip = berlin ? false : 'needs TZ=Europe/Berlin';
  DateTime utc(int month, int day, int hour, [int minute = 0]) =>
      DateTime.utc(2027, month, day, hour, minute).toLocal();

  group('clocks change', skip: skip, () {
    const fixed = ReminderConfig(mode: ReminderMode.fixedTimes);

    test('fixed times stay at their time of day', () {
      for (final (day, now) in [
        (28, DateTime(2027, 3, 27, 23)),
        (31, DateTime(2027, 10, 30, 23)),
      ]) {
        final plan = fixed.plan(lastMeasurement: null, now: now);
        expect(
          [for (final r in plan) (r.at.day, r.at.hour)],
          [(day, 8), (day, 22)],
        );
      }
    });

    test('a time in the missing hour comes late once, not from then on', () {
      final config = fixed.copyWith(times: [2 * 60 + 30]);
      final now = DateTime(2027, 3, 27, 12);
      final next = config.plan(lastMeasurement: null, now: now).single;
      expect(next.at, utc(3, 28, 1, 30));
      final alarm = alarmsFor(next, now).single;
      expect((alarm.at.hour, alarm.at.minute), (2, 30));
      expect(alarm.repeat, AlarmRepeat.daily);

      // Skipped today: weekly alarms, one of them on the short night.
      final early = DateTime(2027, 3, 27, 2);
      final skipping = alarmsFor(
        config.plan(lastMeasurement: early, now: early).single,
        early,
      );
      expect(skipping.length, 7);
      for (final a in skipping) {
        expect((a.at.hour, a.at.minute), (2, 30));
      }
      expect(
        {for (final a in skipping) a.at.weekday}.length,
        7,
      );
    });

    test('an interval counts hours that really pass', () {
      const config = ReminderConfig(
        mode: ReminderMode.interval,
        intervalHours: 4,
      );
      DateTime next(DateTime last) =>
          config.plan(lastMeasurement: last, now: last).single.at;
      expect(next(DateTime(2027, 3, 27, 23)), DateTime(2027, 3, 28, 4));
      // The second 2:30, not the first.
      expect(next(DateTime(2027, 10, 30, 23, 30)), utc(10, 31, 1, 30));
    });

    test('a reading in the hour that comes twice skips by real time', () {
      final config = fixed.copyWith(times: [3 * 60]);
      final now = utc(10, 31, 0, 50);
      DateTime next(DateTime last) =>
          config.plan(lastMeasurement: last, now: now).single.at;
      expect(next(utc(10, 31, 0, 45)), DateTime(2027, 10, 31, 3));
      expect(
        config
            .plan(lastMeasurement: utc(10, 31, 1, 30), now: utc(10, 31, 1, 31))
            .single
            .at,
        DateTime(2027, 11, 1, 3),
      );
    });

    test('fever time counts real hours', () {
      Duration fever(DateTime from, DateTime to) =>
          FeverStats.of([(at: from, centi: 3900), (at: to, centi: 3900)])!
              .feverTime;
      expect(
        fever(DateTime(2027, 3, 28, 1), DateTime(2027, 3, 28, 4)),
        const Duration(hours: 2),
      );
      expect(
        fever(DateTime(2027, 10, 31, 1), DateTime(2027, 10, 31, 4)),
        const Duration(hours: 4),
      );
    });

    test('the time band follows habits for a week after the change', () {
      const eight = DayTimeFilter(8 * 60, toleranceMinutes: 30);
      bool on(int month, int day, int hour, [int minute = 0]) =>
          eight.contains(DateTime(2027, month, day, hour, minute));
      // Spring: what was 8 is now 9.
      expect(on(3, 27, 9), isFalse);
      expect(on(3, 28, 9), isTrue);
      expect(on(3, 28, 8), isTrue);
      expect(on(4, 3, 9, 30), isTrue);
      expect(on(4, 3, 9, 31), isFalse);
      expect(on(4, 3, 7), isFalse);
      expect(on(4, 4, 9), isFalse);
      // Autumn: what was 8 is now 7.
      expect(on(10, 30, 7), isFalse);
      expect(on(10, 31, 7), isTrue);
      expect(on(11, 6, 7), isTrue);
      expect(on(11, 6, 9), isFalse);
      expect(on(11, 7, 7), isFalse);
      expect(eight.byOldClock(DateTime(2027, 3, 29, 9)), isTrue);
      expect(eight.byOldClock(DateTime(2027, 3, 29, 8)), isFalse);
      // Across midnight.
      const late = DayTimeFilter(23 * 60 + 45, toleranceMinutes: 30);
      expect(late.contains(DateTime(2027, 3, 30, 0, 45)), isTrue);
    });

    test('axis labels stay at midnight and round hours', () {
      for (final first in [DateTime(2027, 3, 26), DateTime(2027, 10, 29)]) {
        final last = DateTime(first.year, first.month, first.day + 4);
        final ticks = CustomDays(first, last).period.axisTicks(7);
        expect(ticks.length, 4);
        expect({for (final t in ticks) t.hour}, {0});
      }
      for (final day in [DateTime(2027, 3, 28), DateTime(2027, 10, 31)]) {
        final period = CustomDays(day, day).period;
        expect(period.axisLabel, AxisLabel.time);
        expect(
          [for (final t in period.axisTicks(7)) t.hour],
          [3, 6, 9, 12, 15, 18, 21],
        );
      }
    });
  });

  test('a week gets one label a day, or evenly fewer', () {
    final week = LastHours.week.period(DateTime(2026, 12, 28, 17, 40));
    List<int> days(int max) => [for (final t in week.axisTicks(max)) t.day];
    expect(days(7), [22, 23, 24, 25, 26, 27, 28]);
    expect(days(4), [22, 24, 26, 28]);
  });

  test('periods of any length get few labels', () {
    final from = DateTime(2026, 1, 3, 9, 7);
    for (final minutes in [0, 3, 40, 300, 1440, 5000, 43200, 5000000]) {
      final period = Period(from, from.add(Duration(minutes: minutes)));
      for (final max in [1, 4, 8]) {
        final ticks = period.axisTicks(max);
        expect(ticks.length, lessThanOrEqualTo(max));
        if (max == 8 && minutes > 1) expect(ticks.length, greaterThan(1));
      }
    }
  });
}
