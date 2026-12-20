import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/domain/preferences.dart';
import 'package:feverlog/domain/temperature.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const c = TemperatureUnit.celsius;
  const f = TemperatureUnit.fahrenheit;

  test('reads comma, point and a missing separator', () {
    for (final text in ['38,5', '38.5', ' 38.50 ', '385']) {
      expect(parseTemperature(text, c), 3850, reason: text);
    }
    expect(parseTemperature('38', c), 3800);
    expect(parseTemperature('101', f), parseTemperature('101.0', f));
    expect(parseTemperature('1013', f), parseTemperature('101.3', f));
  });

  test('rejects what is no body temperature', () {
    for (final text in ['', '3', '29.9', '45,1', '3 8', '38.5.1', '38,555']) {
      expect(parseTemperature(text, c), isNull, reason: text);
    }
    expect(parseTemperature('38.5', f), isNull);
  });

  test('every Fahrenheit tenth survives storage', () {
    for (var tenths = 860; tenths <= 1130; tenths++) {
      final text = (tenths / 10).toStringAsFixed(1);
      final centi = parseTemperature(text, f)!;
      expect(centiCelsiusTo(f, centi).toStringAsFixed(1), text);
    }
  });

  test('bands start at their limits', () {
    expect(FeverLevel.of(3749), FeverLevel.none);
    expect(FeverLevel.of(3750), FeverLevel.elevated);
    expect(FeverLevel.of(3800), FeverLevel.fever);
    expect(FeverLevel.of(3900), FeverLevel.high);
  });

  test('a correction is off by default and only then changes the band', () {
    const off = Preferences();
    const on = Preferences(correctionEnabled: true);
    expect(off.estimate(3780, MeasurementSite.armpit), isNull);
    expect(off.level(3780, MeasurementSite.armpit), FeverLevel.elevated);
    expect(on.estimate(3780, MeasurementSite.armpit), 3830);
    expect(on.level(3780, MeasurementSite.armpit), FeverLevel.fever);
    expect(on.estimate(3780, MeasurementSite.rectal), isNull);
  });
}
