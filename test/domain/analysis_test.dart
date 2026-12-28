import 'package:feverlog/domain/analysis.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('axis labels never repeat a date alone', () {
    final from = DateTime(2026, 12, 20);
    AxisLabel over(Duration span) => Period(from, from.add(span)).axisLabel;
    expect(over(const Duration(hours: 24)), AxisLabel.time);
    expect(over(const Duration(hours: 60)), AxisLabel.dateTime);
    expect(over(const Duration(days: 4)), AxisLabel.dateTime);
    expect(over(const Duration(days: 7)), AxisLabel.date);
  });

  FeverPoint at(int hour, int centi) =>
      (at: DateTime.utc(2026, 1, 1, hour), centi: centi);

  test('no readings, no numbers', () => expect(FeverStats.of([]), isNull));

  test('count, extremes and average', () {
    final stats = FeverStats.of([at(0, 3700), at(1, 3900), at(2, 3801)])!;
    expect((stats.count, stats.min, stats.max, stats.average),
        (3, 3700, 3900, 3800));
  });

  test('fever time crosses the threshold between two readings', () {
    expect(FeverStats.of([at(0, 3700), at(4, 3900)])!.feverTime,
        const Duration(hours: 2));
    expect(FeverStats.of([at(0, 3850), at(4, 3800)])!.feverTime,
        const Duration(hours: 4));
    expect(FeverStats.of([at(0, 3900), at(3, 3750)])!.feverTime,
        const Duration(hours: 2));
    expect(FeverStats.of([at(0, 3799), at(3, 3700)])!.feverTime,
        Duration.zero);
  });

  test('a long gap is not filled with fever', () {
    final day = DateTime(2026, 12, 20);
    bool gap(int hours) => FeverStats.of([
          (at: day, centi: 3900),
          (at: day.add(Duration(hours: hours)), centi: 3900),
        ])!
            .hasLongGap;
    expect((gap(12), gap(13)), (false, true));
    expect(FeverStats.of([at(0, 3900), at(13, 3900)])!.feverTime,
        Duration.zero);
  });

  test('custom days include the whole last day', () {
    final period =
        CustomDays(DateTime(2026, 3, 28), DateTime(2026, 3, 29)).period;
    expect(period.contains(DateTime(2026, 3, 28)), isTrue);
    expect(period.contains(DateTime(2026, 3, 29, 23, 59, 59)), isTrue);
    expect(period.contains(DateTime(2026, 3, 30)), isFalse);
  });

  test('time of day ignores the date and wraps around midnight', () {
    const ten = DayTimeFilter(22 * 60);
    expect(ten.contains(DateTime(2026, 1, 1, 21)), isTrue);
    expect(ten.contains(DateTime(2026, 5, 9, 23)), isTrue);
    expect(ten.contains(DateTime(2026, 1, 1, 20, 59)), isFalse);
    expect(ten.contains(DateTime(2026, 1, 1, 10)), isFalse);
    const late = DayTimeFilter(23 * 60 + 45, toleranceMinutes: 30);
    expect(late.contains(DateTime(2026, 1, 2, 0, 15)), isTrue);
    expect(late.contains(DateTime(2026, 1, 2, 0, 16)), isFalse);
    const early = DayTimeFilter(10, toleranceMinutes: 30);
    expect(early.contains(DateTime(2026, 1, 1, 23, 40)), isTrue);
  });

  test('touching periods do not overlap', () {
    final a = Period(DateTime(2026, 1, 1), DateTime(2026, 1, 3));
    expect(a.overlaps(Period(DateTime(2026, 1, 3), DateTime(2026, 1, 4))),
        isFalse);
    expect(a.overlaps(Period(DateTime(2026, 1, 2), DateTime(2026, 1, 4))),
        isTrue);
  });
}
