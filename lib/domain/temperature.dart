/// Temperatures are whole hundredths of a degree Celsius everywhere in the
/// app: exact in the database, and fine enough that a value typed in
/// Fahrenheit comes back as the same tenth.
library;

enum TemperatureUnit { celsius, fahrenheit }

const minCentiCelsius = 3000;
const maxCentiCelsius = 4500;

double centiCelsiusTo(TemperatureUnit unit, int centi) => switch (unit) {
      TemperatureUnit.celsius => centi / 100,
      TemperatureUnit.fahrenheit => centi / 100 * 9 / 5 + 32,
    };

int _toCenti(TemperatureUnit unit, double value) => switch (unit) {
      TemperatureUnit.celsius => (value * 100).round(),
      TemperatureUnit.fahrenheit => ((value - 32) * 5 / 9 * 100).round(),
    };

bool _plausible(int centi) =>
    centi >= minCentiCelsius && centi <= maxCentiCelsius;

/// Reads what was typed, or null if it cannot be a body temperature.
///
/// Comma and point both work. The separator may be left out: "385" is no
/// temperature but 38.5 is, so that is what it means.
int? parseTemperature(String input, TemperatureUnit unit) {
  final text = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{2,4}(\.\d{0,2})?$').hasMatch(text)) return null;
  final value = double.parse(text);
  final direct = _toCenti(unit, value);
  if (_plausible(direct)) return direct;
  if (text.contains('.')) return null;
  final shifted = _toCenti(unit, value / 10);
  return _plausible(shifted) ? shifted : null;
}

/// From here on it counts as fever.
const feverThreshold = 3800;

/// Coarse bands for colour and label. Orientation, not a diagnosis.
enum FeverLevel {
  none,
  elevated,
  fever,
  high;

  static FeverLevel of(int centiCelsius) => switch (centiCelsius) {
        < 3750 => none,
        < feverThreshold => elevated,
        < 3900 => fever,
        _ => high,
      };
}
