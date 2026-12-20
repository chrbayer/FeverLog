import 'package:feverlog/domain/analysis.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

  test('touching periods do not overlap', () {
    final a = Period(DateTime(2026, 1, 1), DateTime(2026, 1, 3));
    expect(a.overlaps(Period(DateTime(2026, 1, 3), DateTime(2026, 1, 4))),
        isFalse);
    expect(a.overlaps(Period(DateTime(2026, 1, 2), DateTime(2026, 1, 4))),
        isTrue);
  });
}
