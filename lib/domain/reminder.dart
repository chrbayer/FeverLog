enum ReminderMode { off, interval, fixedTimes }

/// When to remind one profile of its next reading. Times of day are minutes
/// since midnight.
class ReminderConfig {
  final ReminderMode mode;
  final int intervalHours;
  final List<int> times;

  /// Only for [ReminderMode.interval]: fixed times were chosen on purpose.
  final bool quiet;
  final int quietFrom;
  final int quietTo;

  /// Only for [ReminderMode.fixedTimes]: a reading this many hours before a
  /// time makes it unnecessary; 0 never skips.
  final int skipHours;

  /// Whether saving a reading asks before a reminder is skipped.
  final bool askSkip;

  /// Minutes between repetitions of a reminder nobody has answered with a
  /// reading, one of [repeatChoices]; 0 reminds once.
  final int repeatMinutes;

  /// A time the user wants to be reminded at despite a reading before.
  final int? keepAtMs;

  /// When the times were last changed: nothing before that was missed. Null
  /// for settings from before 1.0.3.
  final int? changedAtMs;

  /// The overdue reminder the user does not want to see any more.
  final int? dismissedMs;

  const ReminderConfig({
    this.mode = ReminderMode.off,
    this.intervalHours = 4,
    this.times = const [8 * 60, 22 * 60],
    this.quiet = false,
    this.quietFrom = 22 * 60,
    this.quietTo = 7 * 60,
    this.skipHours = 1,
    this.askSkip = true,
    this.repeatMinutes = 0,
    this.keepAtMs,
    this.changedAtMs,
    this.dismissedMs,
  });

  static const maxIntervalHours = 24;
  static const maxTimes = 12;

  static const maxSkipHours = 6;

  static const repeatChoices = [5, 10, 15, 20, 30];

  /// A reminder at bedtime must not go on all night.
  static const repeatFor = Duration(hours: 2);

  /// Repetitions are single alarms, and Android allows an app only so many.
  /// Every start of the app and every reading plans the next days anew.
  static const repeatDays = 3;

  /// How long a missed reading is worth pointing out: one from the evening
  /// still shows in the morning, but not when the next evening comes.
  static const overdueFor = Duration(hours: 12);

  ReminderConfig copyWith({
    ReminderMode? mode,
    int? intervalHours,
    List<int>? times,
    bool? quiet,
    int? quietFrom,
    int? quietTo,
    int? skipHours,
    bool? askSkip,
    int? repeatMinutes,
    int? Function()? keepAtMs,
    int? changedAtMs,
    int? dismissedMs,
  }) => ReminderConfig(
    mode: mode ?? this.mode,
    intervalHours: intervalHours ?? this.intervalHours,
    times: times ?? this.times,
    quiet: quiet ?? this.quiet,
    quietFrom: quietFrom ?? this.quietFrom,
    quietTo: quietTo ?? this.quietTo,
    skipHours: skipHours ?? this.skipHours,
    askSkip: askSkip ?? this.askSkip,
    repeatMinutes: repeatMinutes ?? this.repeatMinutes,
    keepAtMs: keepAtMs == null ? this.keepAtMs : keepAtMs(),
    changedAtMs: changedAtMs ?? this.changedAtMs,
    dismissedMs: dismissedMs ?? this.dismissedMs,
  );

  Map<String, Object> toJson() => {
    'mode': mode.name,
    'intervalHours': intervalHours,
    'times': times,
    'quiet': quiet,
    'quietFrom': quietFrom,
    'quietTo': quietTo,
    'skipHours': skipHours,
    'askSkip': askSkip,
    'repeatMinutes': repeatMinutes,
    'keepAtMs': ?keepAtMs,
    'changedAtMs': ?changedAtMs,
    'dismissedMs': ?dismissedMs,
  };

  /// Anything unreadable means no reminder rather than an error: this must
  /// never keep the readings from being shown.
  factory ReminderConfig.fromJson(Object? json) {
    try {
      final map = json as Map<String, dynamic>;
      int minute(String key) => (map[key] as int) % _minutesPerDay;
      return ReminderConfig(
        mode: ReminderMode.values.byName(map['mode'] as String),
        intervalHours: (map['intervalHours'] as int).clamp(1, maxIntervalHours),
        times:
            ({for (final t in map['times'] as List) t as int}
                    .where((t) => t >= 0 && t < _minutesPerDay)
                    .toList()
                  ..sort())
                .take(maxTimes)
                .toList(),
        quiet: map['quiet'] as bool,
        quietFrom: minute('quietFrom'),
        quietTo: minute('quietTo'),
        // Missing before 0.5.0.
        skipHours: (map['skipHours'] as int? ?? 1).clamp(0, maxSkipHours),
        askSkip: map['askSkip'] as bool? ?? true,
        // Missing before 1.0.4.
        repeatMinutes: repeatChoices.contains(map['repeatMinutes'])
            ? map['repeatMinutes'] as int
            : 0,
        keepAtMs: map['keepAtMs'] as int?,
        // Missing before 1.0.3.
        changedAtMs: map['changedAtMs'] as int?,
        dismissedMs: map['dismissedMs'] as int?,
      );
    } catch (_) {
      return const ReminderConfig();
    }
  }

  static const _minutesPerDay = 24 * 60;

  /// What is due after [now], earliest first. An interval counts from the
  /// last reading and reminds once; fixed times repeat every day.
  List<PlannedReminder> plan({
    required DateTime? lastMeasurement,
    required DateTime now,
  }) {
    switch (mode) {
      case ReminderMode.off:
        return const [];
      case ReminderMode.interval:
        if (lastMeasurement == null) return const [];
        final at = _afterQuiet(
          lastMeasurement.add(Duration(hours: intervalHours)),
        );
        return [if (at.isAfter(now)) (at: at, dailyMinute: null)];
      case ReminderMode.fixedTimes:
        return [
          for (final minute in times)
            (at: _nextFixed(minute, lastMeasurement, now), dailyMinute: minute),
        ]..sort((a, b) => a.at.compareTo(b.at));
    }
  }

  /// The reminder that came due before [now] without a reading since, if it
  /// is still worth showing. Android may hold a notification back, and
  /// opening the app plans everything anew, so it must not depend on one.
  /// Of several fixed times only the latest counts.
  DateTime? overdue({
    required DateTime? lastMeasurement,
    required DateTime now,
  }) {
    final last = lastMeasurement;
    DateTime? at;
    switch (mode) {
      case ReminderMode.off:
        return null;
      case ReminderMode.interval:
        if (last == null) return null;
        at = _afterQuiet(last.add(Duration(hours: intervalHours)));
      case ReminderMode.fixedTimes:
        for (final minute in times) {
          for (final offset in const [-1, 0]) {
            final time = _onDay(now, offset, minute);
            if (time.isAfter(now)) continue;
            if (at == null || time.isAfter(at)) at = time;
          }
        }
        if (at == null || _skips(at, last)) return null;
    }
    final ms = at.millisecondsSinceEpoch;
    final over =
        at.isAfter(now) ||
        now.difference(at) >= overdueFor ||
        (last != null && !last.isBefore(at)) ||
        ms < (changedAtMs ?? 0) ||
        ms <= (dismissedMs ?? 0);
    return over ? null : at;
  }

  /// The repetitions after [now], earliest first, each with the reminder it
  /// belongs to. They end with a reading, when the next reminder comes, when
  /// the quiet time begins or after [repeatFor].
  List<RepeatedReminder> repeats({
    required DateTime? lastMeasurement,
    required DateTime now,
  }) {
    if (repeatMinutes == 0) return const [];
    final coming = mode == ReminderMode.fixedTimes
        ? [
            for (var day = 0; day < repeatDays; day++)
              for (final minute in times) _onDay(now, day, minute),
          ].where((at) => at.isAfter(now) && !_skips(at, lastMeasurement))
        : plan(lastMeasurement: lastMeasurement, now: now).map((r) => r.at);
    final due = [
      ?overdue(lastMeasurement: lastMeasurement, now: now),
      ...coming,
    ]..sort();
    final result = <RepeatedReminder>[];
    for (final (i, first) in due.indexed) {
      final next = i + 1 < due.length ? due[i + 1] : null;
      for (
        var after = repeatMinutes;
        after <= repeatFor.inMinutes;
        after += repeatMinutes
      ) {
        final at = first.add(Duration(minutes: after));
        if (next != null && !at.isBefore(next)) break;
        if (mode == ReminderMode.interval && _afterQuiet(at) != at) break;
        if (at.isAfter(now)) result.add((at: at, due: first));
      }
    }
    return result;
  }

  /// Whether [other] reminds at the same times.
  bool sameTimes(ReminderConfig other) =>
      mode == other.mode &&
      intervalHours == other.intervalHours &&
      times.join(',') == other.times.join(',') &&
      quiet == other.quiet &&
      quietFrom == other.quietFrom &&
      quietTo == other.quietTo;

  /// The reminder that a reading at [reading] makes unnecessary, if the one
  /// before, at [previous], did not already: the user may want to know.
  DateTime? skippedBy(
    DateTime reading, {
    required DateTime? previous,
    required DateTime now,
  }) {
    if (mode != ReminderMode.fixedTimes || skipHours == 0) return null;
    final before = plan(lastMeasurement: previous, now: now);
    final after = {
      for (final r in plan(lastMeasurement: reading, now: now)) r.at,
    };
    return before
        .map((r) => r.at)
        .where((at) => !after.contains(at))
        .firstOrNull;
  }

  bool _skips(DateTime at, DateTime? last) =>
      skipHours > 0 &&
      last != null &&
      !last.isBefore(at.subtract(Duration(hours: skipHours))) &&
      at.millisecondsSinceEpoch != keepAtMs;

  // By calendar day, not by 24 hours: those differ when clocks change.
  static DateTime _onDay(DateTime now, int offset, int minute) => DateTime(
    now.year,
    now.month,
    now.day + offset,
    minute ~/ 60,
    minute % 60,
  );

  DateTime _nextFixed(int minute, DateTime? last, DateTime now) {
    for (var offset = 0; ; offset++) {
      final at = _onDay(now, offset, minute);
      if (!at.isAfter(now)) continue;
      if (!_skips(at, last)) return at;
    }
  }

  DateTime _afterQuiet(DateTime at) {
    if (!quiet || quietFrom == quietTo) return at;
    final minute = at.hour * 60 + at.minute;
    final overnight = quietFrom > quietTo;
    final inside = overnight
        ? minute >= quietFrom || minute < quietTo
        : minute >= quietFrom && minute < quietTo;
    if (!inside) return at;
    final nextDay = overnight && minute >= quietFrom;
    return DateTime(
      at.year,
      at.month,
      at.day + (nextDay ? 1 : 0),
      quietTo ~/ 60,
      quietTo % 60,
    );
  }
}

/// [dailyMinute] is the time of day a fixed reminder repeats at, null for one
/// that comes once. [at] can differ from it: on the night the clocks go
/// forward, 2:30 does not exist and becomes 3:30.
typedef PlannedReminder = ({DateTime at, int? dailyMinute});

/// A repetition at [at] of the reminder that came at [due].
typedef RepeatedReminder = ({DateTime at, DateTime due});

enum AlarmRepeat { once, daily, weekly }

/// Of a repeating alarm only the time of day and the weekday of [at] count.
typedef Alarm = ({DateTime at, AlarmRepeat repeat});

/// The alarms that make up [reminder].
///
/// A repeating alarm always starts at its next turn; Android's side ignores
/// a later start. Skipping today therefore takes one weekly alarm for each
/// of the other weekdays and a single one for today's weekday next week. By
/// then a reading or a start of the app has planned it all anew.
List<Alarm> alarmsFor(PlannedReminder reminder, DateTime now) {
  final at = reminder.at;
  final minute = reminder.dailyMinute;
  if (minute == null) return [(at: at, repeat: AlarmRepeat.once)];
  DateTime later(int days) => DateTime(
    at.year,
    at.month,
    at.day + days,
    minute ~/ 60,
    minute % 60,
  );
  // A repeating alarm must not take over the hour the clocks were moved by
  // on its first day, so it starts from the same weekday a week or two on.
  DateTime pattern(int days) {
    for (var week = 0; week < 3; week++) {
      final day = later(days + 7 * week);
      if (day.hour * 60 + day.minute == minute) return day;
    }
    return later(days);
  }

  if (!later(-1).isAfter(now)) {
    return [(at: pattern(0), repeat: AlarmRepeat.daily)];
  }
  return [
    for (var day = 0; day < 6; day++)
      (at: pattern(day), repeat: AlarmRepeat.weekly),
    (at: later(6), repeat: AlarmRepeat.once),
  ];
}
