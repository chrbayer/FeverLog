import 'package:feverlog/domain/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 20, 12);
  List<DateTime> plan(ReminderConfig config, [DateTime? last]) =>
      [for (final r in config.plan(lastMeasurement: last, now: now)) r.at];

  test('off by default', () {
    expect(plan(const ReminderConfig(), now), isEmpty);
  });

  group('after some hours', () {
    const config = ReminderConfig(mode: ReminderMode.interval);

    test('counts from the last reading and does not nag about old ones', () {
      expect(plan(config), isEmpty);
      expect(plan(config, DateTime(2026, 12, 20, 11)),
          [DateTime(2026, 12, 20, 15)]);
      expect(plan(config, DateTime(2026, 12, 20, 8)), isEmpty);
    });

    test('waits for the end of the quiet time', () {
      final quiet = config.copyWith(quiet: true, intervalHours: 11);
      DateTime at(DateTime last) => plan(quiet, last).single;
      expect(at(DateTime(2026, 12, 20, 11)), DateTime(2026, 12, 21, 7));
      expect(at(DateTime(2026, 12, 20, 14)), DateTime(2026, 12, 21, 7));
      expect(at(DateTime(2026, 12, 20, 10, 59)),
          DateTime(2026, 12, 20, 21, 59));
      expect(at(DateTime(2026, 12, 20, 20)), DateTime(2026, 12, 21, 7));
      final noon = config.copyWith(
          quiet: true, quietFrom: 13 * 60, quietTo: 15 * 60, intervalHours: 2);
      expect(plan(noon, DateTime(2026, 12, 20, 11, 30)),
          [DateTime(2026, 12, 20, 15)]);
    });
  });

  group('at fixed times', () {
    const config = ReminderConfig(mode: ReminderMode.fixedTimes);

    test('every one at its next turn, with or without readings', () {
      expect(plan(config),
          [DateTime(2026, 12, 20, 22), DateTime(2026, 12, 21, 8)]);
    });

    test('a reading shortly before makes it wait for the next day', () {
      final soon = config.copyWith(times: [12 * 60 + 30]);
      expect(plan(soon, DateTime(2026, 12, 20, 11, 40)),
          [DateTime(2026, 12, 21, 12, 30)]);
      expect(plan(soon, DateTime(2026, 12, 20, 11, 20)),
          [DateTime(2026, 12, 20, 12, 30)]);
    });

    test('skipping today still covers every following day', () {
      final soon = config.copyWith(times: [12 * 60 + 30]);
      List<Alarm> alarms(DateTime? last) => alarmsFor(
          soon.plan(lastMeasurement: last, now: now).single, now);
      expect(alarms(null),
          [(at: DateTime(2026, 12, 20, 12, 30), repeat: AlarmRepeat.daily)]);
      final skipping = alarms(now);
      expect([for (final a in skipping) a.at],
          [for (var d = 21; d <= 27; d++) DateTime(2026, 12, d, 12, 30)]);
      // A weekly alarm on today's weekday would go off today.
      expect(skipping.where((a) => a.repeat == AlarmRepeat.weekly),
          everyElement(predicate<Alarm>((a) => a.at.weekday != now.weekday)));
      expect(skipping.last.repeat, AlarmRepeat.once);
    });

    test('a time already past today simply repeats daily', () {
      final early = config.copyWith(times: [8 * 60]);
      expect(
          alarmsFor(early.plan(lastMeasurement: now, now: now).single, now),
          [(at: DateTime(2026, 12, 21, 8), repeat: AlarmRepeat.daily)]);
    });

    test('without any time there is nothing to plan', () {
      expect(plan(config.copyWith(times: [])), isEmpty);
    });
  });

  test('survives storage, and damaged storage means off', () {
    const config = ReminderConfig(
        mode: ReminderMode.fixedTimes, times: [60, 900], quiet: true);
    final json = config.toJson();
    expect(ReminderConfig.fromJson({...json}).toJson(), json);
    for (final bad in [null, 3, <String, dynamic>{}, {...json, 'mode': 'x'}]) {
      expect(ReminderConfig.fromJson(bad).mode, ReminderMode.off);
    }
  });
}
