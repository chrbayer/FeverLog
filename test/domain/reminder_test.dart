import 'dart:convert';

import 'package:feverlog/domain/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 20, 12);
  List<DateTime> plan(ReminderConfig config, [DateTime? last]) => [
    for (final r in config.plan(lastMeasurement: last, now: now)) r.at,
  ];

  test('off by default', () {
    expect(plan(const ReminderConfig(), now), isEmpty);
  });

  group('after some hours', () {
    const config = ReminderConfig(mode: ReminderMode.interval);

    test('counts from the last reading and does not nag about old ones', () {
      expect(plan(config), isEmpty);
      expect(plan(config, DateTime(2026, 12, 20, 11)), [
        DateTime(2026, 12, 20, 15),
      ]);
      expect(plan(config, DateTime(2026, 12, 20, 8)), isEmpty);
    });

    test('waits for the end of the quiet time', () {
      final quiet = config.copyWith(quiet: true, intervalHours: 11);
      DateTime at(DateTime last) => plan(quiet, last).single;
      expect(at(DateTime(2026, 12, 20, 11)), DateTime(2026, 12, 21, 7));
      expect(at(DateTime(2026, 12, 20, 14)), DateTime(2026, 12, 21, 7));
      expect(
        at(DateTime(2026, 12, 20, 10, 59)),
        DateTime(2026, 12, 20, 21, 59),
      );
      expect(at(DateTime(2026, 12, 20, 20)), DateTime(2026, 12, 21, 7));
      final noon = config.copyWith(
        quiet: true,
        quietFrom: 13 * 60,
        quietTo: 15 * 60,
        intervalHours: 2,
      );
      expect(plan(noon, DateTime(2026, 12, 20, 11, 30)), [
        DateTime(2026, 12, 20, 15),
      ]);
    });
  });

  group('at fixed times', () {
    const config = ReminderConfig(mode: ReminderMode.fixedTimes);

    test('every one at its next turn, with or without readings', () {
      expect(plan(config), [
        DateTime(2026, 12, 20, 22),
        DateTime(2026, 12, 21, 8),
      ]);
    });

    test('a reading shortly before makes it wait for the next day', () {
      final soon = config.copyWith(times: [12 * 60 + 30]);
      expect(plan(soon, DateTime(2026, 12, 20, 11, 40)), [
        DateTime(2026, 12, 21, 12, 30),
      ]);
      expect(plan(soon, DateTime(2026, 12, 20, 11, 20)), [
        DateTime(2026, 12, 20, 12, 30),
      ]);
    });

    test('skipping today still covers every following day', () {
      final soon = config.copyWith(times: [12 * 60 + 30]);
      List<Alarm> alarms(DateTime? last) =>
          alarmsFor(soon.plan(lastMeasurement: last, now: now).single, now);
      expect(alarms(null), [
        (at: DateTime(2026, 12, 20, 12, 30), repeat: AlarmRepeat.daily),
      ]);
      final skipping = alarms(now);
      expect(
        [for (final a in skipping) a.at],
        [for (var d = 21; d <= 27; d++) DateTime(2026, 12, d, 12, 30)],
      );
      // A weekly alarm on today's weekday would go off today.
      expect(
        skipping.where((a) => a.repeat == AlarmRepeat.weekly),
        everyElement(predicate<Alarm>((a) => a.at.weekday != now.weekday)),
      );
      expect(skipping.last.repeat, AlarmRepeat.once);
    });

    test('a time already past today simply repeats daily', () {
      final early = config.copyWith(times: [8 * 60]);
      expect(
        alarmsFor(early.plan(lastMeasurement: now, now: now).single, now),
        [(at: DateTime(2026, 12, 21, 8), repeat: AlarmRepeat.daily)],
      );
    });

    test('how long before a reading counts can be set, or never', () {
      final soon = config.copyWith(times: [12 * 60 + 30]);
      final reading = DateTime(2026, 12, 20, 10);
      expect(plan(soon, reading), [DateTime(2026, 12, 20, 12, 30)]);
      expect(plan(soon.copyWith(skipHours: 3), reading), [
        DateTime(2026, 12, 21, 12, 30),
      ]);
      expect(plan(soon.copyWith(skipHours: 0), now), [
        DateTime(2026, 12, 20, 12, 30),
      ]);
    });

    test('a kept time comes despite the reading, only that one', () {
      final soon = config.copyWith(times: [12 * 60 + 30]);
      final kept = soon.copyWith(
        keepAtMs: () => DateTime(2026, 12, 20, 12, 30).millisecondsSinceEpoch,
      );
      expect(plan(kept, now), [DateTime(2026, 12, 20, 12, 30)]);
      expect(plan(kept, now), plan(soon));
      expect(
        plan(kept, DateTime(2026, 12, 21, 12)).first,
        DateTime(2026, 12, 20, 12, 30),
      );
    });

    test('says which reminder a new reading skips, once', () {
      final soon = config.copyWith(times: [12 * 60 + 30, 22 * 60]);
      DateTime? skipped(DateTime reading, [DateTime? previous]) =>
          soon.skippedBy(reading, previous: previous, now: now);
      expect(skipped(now), DateTime(2026, 12, 20, 12, 30));
      expect(skipped(now, DateTime(2026, 12, 20, 11, 50)), isNull);
      expect(skipped(DateTime(2026, 12, 20, 9)), isNull);
      expect(
        soon.copyWith(skipHours: 0).skippedBy(now, previous: null, now: now),
        isNull,
      );
      expect(
        const ReminderConfig(mode: ReminderMode.interval)
            .skippedBy(now, previous: null, now: now),
        isNull,
      );
    });

    test('settings from before 0.5.0 keep their old behaviour', () {
      final json = config.toJson()
        ..remove('skipHours')
        ..remove('askSkip')
        ..remove('keepAtMs');
      final read = ReminderConfig.fromJson(json);
      expect(read.mode, ReminderMode.fixedTimes);
      expect((read.skipHours, read.askSkip, read.keepAtMs), (1, true, null));
      final kept = config.copyWith(
        skipHours: 4,
        askSkip: false,
        keepAtMs: () => 5,
      );
      final back = ReminderConfig.fromJson(kept.toJson());
      expect((back.skipHours, back.askSkip, back.keepAtMs), (4, false, 5));
    });

    test('without any time there is nothing to plan', () {
      expect(plan(config.copyWith(times: [])), isEmpty);
    });
  });

  group('overdue', () {
    DateTime at(int hour, [int minute = 0, int day = 20]) =>
        DateTime(2026, 12, day, hour, minute);
    const interval = ReminderConfig(
      mode: ReminderMode.interval,
      intervalHours: 1,
    );
    const fixed = ReminderConfig(mode: ReminderMode.fixedTimes);

    test('an interval, until measured or twelve hours are over', () {
      DateTime? due(DateTime? last, DateTime now) =>
          interval.overdue(lastMeasurement: last, now: now);
      expect(due(at(19, 28), at(20, 27)), isNull);
      expect(due(at(19, 28), at(20, 28)), at(20, 28));
      expect(due(at(19, 28), at(20, 56)), at(20, 28));
      expect(due(at(19, 28), at(8, 27, 21)), at(20, 28));
      expect(due(at(19, 28), at(8, 28, 21)), isNull);
      expect(due(at(20, 50), at(20, 56)), isNull);
      expect(due(null, at(20, 56)), isNull);
      expect(
        const ReminderConfig().overdue(lastMeasurement: at(1), now: at(9)),
        isNull,
      );
      // Not before the quiet time is over.
      final quiet = interval.copyWith(quiet: true);
      expect(
        quiet.overdue(lastMeasurement: at(22), now: at(6, 59, 21)),
        isNull,
      );
      expect(
        quiet.overdue(lastMeasurement: at(22), now: at(9, 0, 21)),
        at(7, 0, 21),
      );
    });

    test('only the latest fixed time, also from the evening before', () {
      DateTime? due(DateTime? last, DateTime now) =>
          fixed.overdue(lastMeasurement: last, now: now);
      expect(due(null, at(7, 59)), at(22, 0, 19));
      expect(due(null, at(8)), at(8));
      expect(due(null, at(19, 59)), at(8));
      expect(due(null, at(20)), isNull);
      expect(due(null, at(22, 5)), at(22));
      expect(due(at(8, 1), at(9)), isNull);
      // Shortly before made it unnecessary, long before did not.
      expect(due(at(7, 30), at(9)), isNull);
      expect(due(at(6), at(9)), at(8));
    });

    test('not for times set later, nor after it was hidden', () {
      DateTime? due(ReminderConfig config) =>
          config.overdue(lastMeasurement: null, now: at(9));
      int ms(DateTime at) => at.millisecondsSinceEpoch;
      expect(due(fixed.copyWith(changedAtMs: ms(at(8, 30)))), isNull);
      expect(due(fixed.copyWith(changedAtMs: ms(at(7)))), at(8));
      final hidden = fixed.copyWith(dismissedMs: ms(at(8)));
      expect(due(hidden), isNull);
      expect(hidden.overdue(lastMeasurement: null, now: at(23)), at(22));
      final stored = ReminderConfig.fromJson(
        jsonDecode(jsonEncode(hidden.copyWith(changedAtMs: 5).toJson())),
      );
      expect((stored.dismissedMs, stored.changedAtMs), (ms(at(8)), 5));
      expect(stored.sameTimes(fixed), isTrue);
      expect(stored.sameTimes(fixed.copyWith(times: [60])), isFalse);
    });
  });

  group('repeated until measured', () {
    const fixed = ReminderConfig(
      mode: ReminderMode.fixedTimes,
      times: [11 * 60 + 45, 22 * 60],
      repeatMinutes: 10,
    );
    List<DateTime> at(ReminderConfig config, [DateTime? last]) => [
      for (final r in config.repeats(lastMeasurement: last, now: now)) r.at,
    ];
    DateTime day(int d, int h, int m) => DateTime(2026, 12, d, h, m);

    test('not unless asked for', () {
      expect(at(fixed.copyWith(repeatMinutes: 0)), isEmpty);
      expect(at(fixed.copyWith(mode: ReminderMode.off)), isEmpty);
    });

    test('goes on for a reminder that is due, for two hours', () {
      final all = at(fixed);
      expect(all.take(2), [day(20, 12, 5), day(20, 12, 15)]);
      expect(all.where((t) => t.isBefore(day(20, 20, 0))).last,
          day(20, 13, 45));
      expect(all, contains(day(20, 22, 10)));
      expect(all, contains(day(21, 0, 0)));
      expect(all, isNot(contains(day(21, 0, 10))));
      expect(all.last, day(22, 24, 0));
    });

    test('a reading or hiding it ends that one only', () {
      expect(at(fixed, day(20, 11, 50)).first, day(20, 22, 10));
      final hidden = fixed.copyWith(
          dismissedMs: day(20, 11, 45).millisecondsSinceEpoch);
      expect(at(hidden).first, day(20, 22, 10));
    });

    test('a reading shortly before skips its repetitions too', () {
      final soon = fixed.copyWith(times: [12 * 60 + 30]);
      expect(at(soon, day(20, 11, 50)).first, day(21, 12, 40));
    });

    test('ends when the next reminder comes', () {
      final close = fixed.copyWith(times: [13 * 60, 13 * 60 + 20]);
      final all = close.repeats(lastMeasurement: null, now: now);
      expect(all.first, (at: day(20, 13, 10), due: day(20, 13, 0)));
      expect(all[1], (at: day(20, 13, 30), due: day(20, 13, 20)));
    });

    test('an interval, but not into the quiet time', () {
      final config = fixed.copyWith(
        mode: ReminderMode.interval,
        intervalHours: 4,
        repeatMinutes: 30,
      );
      expect(at(config, day(20, 9, 0)), [
        day(20, 13, 30), day(20, 14, 0), day(20, 14, 30), day(20, 15, 0), //
      ]);
      expect(at(config, day(20, 7, 50)).first, day(20, 12, 20));
      expect(
        at(config.copyWith(quiet: true, quietFrom: 14 * 60), day(20, 9, 0)),
        [day(20, 13, 30)],
      );
    });

    test('is stored; older settings and odd values mean once', () {
      final json = fixed.toJson();
      expect(ReminderConfig.fromJson({...json}).repeatMinutes, 10);
      expect(ReminderConfig.fromJson({...json, 'repeatMinutes': 1})
          .repeatMinutes, 0);
      json.remove('repeatMinutes');
      final old = ReminderConfig.fromJson({...json});
      expect(old.repeatMinutes, 0);
      expect(old.mode, ReminderMode.fixedTimes);
    });
  });

  test('survives storage, and damaged storage means off', () {
    const config = ReminderConfig(
      mode: ReminderMode.fixedTimes,
      times: [60, 900],
      quiet: true,
    );
    final json = config.toJson();
    expect(ReminderConfig.fromJson({...json}).toJson(), json);
    for (final bad in [
      null,
      3,
      <String, dynamic>{},
      {...json, 'mode': 'x'},
    ]) {
      expect(ReminderConfig.fromJson(bad).mode, ReminderMode.off);
    }
  });
}
