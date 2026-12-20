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

  const ReminderConfig({
    this.mode = ReminderMode.off,
    this.intervalHours = 4,
    this.times = const [8 * 60, 22 * 60],
    this.quiet = false,
    this.quietFrom = 22 * 60,
    this.quietTo = 7 * 60,
  });

  static const maxIntervalHours = 24;
  static const maxTimes = 12;

  /// A reading this shortly before a fixed time makes it unnecessary.
  static const alreadyMeasured = Duration(hours: 1);

  ReminderConfig copyWith({
    ReminderMode? mode,
    int? intervalHours,
    List<int>? times,
    bool? quiet,
    int? quietFrom,
    int? quietTo,
  }) =>
      ReminderConfig(
        mode: mode ?? this.mode,
        intervalHours: intervalHours ?? this.intervalHours,
        times: times ?? this.times,
        quiet: quiet ?? this.quiet,
        quietFrom: quietFrom ?? this.quietFrom,
        quietTo: quietTo ?? this.quietTo,
      );

  Map<String, Object> toJson() => {
        'mode': mode.name,
        'intervalHours': intervalHours,
        'times': times,
        'quiet': quiet,
        'quietFrom': quietFrom,
        'quietTo': quietTo,
      };

  /// Anything unreadable means no reminder rather than an error: this must
  /// never keep the readings from being shown.
  factory ReminderConfig.fromJson(Object? json) {
    try {
      final map = json as Map<String, dynamic>;
      int minute(String key) => (map[key] as int) % _minutesPerDay;
      return ReminderConfig(
        mode: ReminderMode.values.byName(map['mode'] as String),
        intervalHours:
            (map['intervalHours'] as int).clamp(1, maxIntervalHours),
        times: ({for (final t in map['times'] as List) t as int}
                .where((t) => t >= 0 && t < _minutesPerDay)
                .toList()
              ..sort())
            .take(maxTimes)
            .toList(),
        quiet: map['quiet'] as bool,
        quietFrom: minute('quietFrom'),
        quietTo: minute('quietTo'),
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
            lastMeasurement.add(Duration(hours: intervalHours)));
        return [if (at.isAfter(now)) (at: at, daily: false)];
      case ReminderMode.fixedTimes:
        return [
          for (final minute in times)
            (at: _nextFixed(minute, lastMeasurement, now), daily: true),
        ]..sort((a, b) => a.at.compareTo(b.at));
    }
  }

  static DateTime _nextFixed(int minute, DateTime? last, DateTime now) {
    // By calendar day, not by 24 hours: those differ when clocks change.
    DateTime onDay(int offset) => DateTime(
        now.year, now.month, now.day + offset, minute ~/ 60, minute % 60);
    for (var offset = 0;; offset++) {
      final at = onDay(offset);
      if (!at.isAfter(now)) continue;
      final done =
          last != null && !last.isBefore(at.subtract(alreadyMeasured));
      if (!done) return at;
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
    return DateTime(at.year, at.month, at.day + (nextDay ? 1 : 0),
        quietTo ~/ 60, quietTo % 60);
  }
}

typedef PlannedReminder = ({DateTime at, bool daily});

enum AlarmRepeat { once, daily, weekly }

typedef Alarm = ({DateTime at, AlarmRepeat repeat});

/// The alarms that make up [reminder].
///
/// A repeating alarm always starts at its next turn; Android's side ignores
/// a later start. Skipping today therefore takes one weekly alarm for each
/// of the other weekdays and a single one for today's weekday next week. By
/// then a reading or a start of the app has planned it all anew.
List<Alarm> alarmsFor(PlannedReminder reminder, DateTime now) {
  final at = reminder.at;
  if (!reminder.daily) return [(at: at, repeat: AlarmRepeat.once)];
  DateTime later(int days) =>
      DateTime(at.year, at.month, at.day + days, at.hour, at.minute);
  if (!later(-1).isAfter(now)) return [(at: at, repeat: AlarmRepeat.daily)];
  return [
    for (var day = 0; day < 6; day++)
      (at: later(day), repeat: AlarmRepeat.weekly),
    (at: later(6), repeat: AlarmRepeat.once),
  ];
}
