import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/db/app_database.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/reminder.dart';
import '../l10n/l10n.dart';

/// Keeps Android's scheduled notifications in step with the database: every
/// change to readings, profiles or settings plans them anew.
class ReminderScheduler {
  final AppDatabase _db;
  final void Function(int profileId) onOpened;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _dirty = false;
  bool _running = false;

  ReminderScheduler(this._db, {required this.onOpened});

  /// Android allows an app 500 alarms.
  static const _maxAlarms = 400;

  static const _system = MethodChannel('com.chrbayer.feverlog/system');

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> start() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification')),
      onDidReceiveNotificationResponse: _opened,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _opened(launch!.notificationResponse);
    }
    _db
        .tableUpdates(TableUpdateQuery.onAllTables(
            [_db.profiles, _db.measurements, _db.appSettings]))
        .listen((_) => unawaited(sync()));
    // The device may have changed its time zone in the meantime.
    AppLifecycleListener(onResume: () => unawaited(sync()));
    await sync();
  }

  void _opened(NotificationResponse? response) {
    final profileId = int.tryParse(response?.payload ?? '');
    if (profileId != null) onOpened(profileId);
  }

  Future<bool> isAllowed() async =>
      await _android?.areNotificationsEnabled() ?? false;

  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  /// Whether reminders come on the minute rather than when Android sees fit.
  Future<bool> isExact() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  /// Opens the system switch for alarms and reminders; true if allowed then.
  Future<bool> requestExact() async {
    await _android?.requestExactAlarmsPermission();
    await sync();
    return isExact();
  }

  /// Xiaomi drops an app's alarms when it is swiped away, unless the user
  /// allows autostart and lifts the battery limits.
  Future<bool> isXiaomi() async =>
      await _system.invokeMethod<bool>('isXiaomi') ?? false;

  Future<void> openAutostart() => _system.invokeMethod('openAutostart');

  Future<void> openAppSettings() => _system.invokeMethod('openAppSettings');

  /// One run at a time; a change during a run starts another.
  Future<void> sync() async {
    _dirty = true;
    if (_running) return;
    _running = true;
    try {
      while (_dirty) {
        _dirty = false;
        await _planAll();
      }
    } catch (error, stack) {
      // A reminder that fails must not take the app down with it.
      debugPrint('Reminders not scheduled: $error\n$stack');
    } finally {
      _running = false;
    }
  }

  Future<tz.Location> _location() async {
    try {
      return tz.getLocation(
          await _system.invokeMethod<String>('timeZone') ?? 'UTC');
    } catch (_) {
      // Right until the clocks change, and planned again on every start.
      return tz.UTC;
    }
  }

  Future<void> _planAll() async {
    final preferences = await SettingsRepository(_db).read();
    final profiles = await _db.select(_db.profiles).get();
    final latest = _db.measurements.measuredAtMs.max();
    final rows = await (_db.selectOnly(_db.measurements)
          ..addColumns([_db.measurements.profileId, latest])
          ..groupBy([_db.measurements.profileId]))
        .get();
    final lastByProfile = {
      for (final row in rows)
        row.read(_db.measurements.profileId)!:
            DateTime.fromMillisecondsSinceEpoch(row.read(latest)!),
    };

    final location = await _location();
    final l10n = lookupAppLocalizations(resolveAppLocale(
        PlatformDispatcher.instance.locale, AppLocalizations.supportedLocales));
    NotificationDetails details({int? timeoutAfter}) => NotificationDetails(
      android: AndroidNotificationDetails(
        'reminder',
        l10n.reminder,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        // Who is ill is nobody's business on a locked screen.
        visibility: NotificationVisibility.private,
        timeoutAfter: timeoutAfter,
      ),
    );

    // The permission can be taken back at any time; then a reminder comes a
    // few minutes late rather than not at all.
    final mode = await isExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    await _plugin.cancelAll();
    final now = DateTime.now();
    var id = 0;
    final repeats = <({Profile profile, int minutes, RepeatedReminder repeat})>[];
    for (final profile in profiles) {
      final config = preferences.reminderFor(profile.id);
      final last = lastByProfile[profile.id];
      final plan = config.plan(lastMeasurement: last, now: now);
      for (final repeat in config.repeats(lastMeasurement: last, now: now)) {
        repeats.add((
          profile: profile,
          minutes: config.repeatMinutes,
          repeat: repeat,
        ));
      }
      for (final alarm in plan.expand((r) => alarmsFor(r, now))) {
        await _plugin.zonedSchedule(
          id: id++,
          title: l10n.reminderTitle,
          body: profile.name,
          payload: '${profile.id}',
          // The plugin passes on a local time without its offset. When the
          // clocks go back an hour comes twice, and a single alarm in it
          // would go off an hour early; in UTC it is always clear.
          scheduledDate: tz.TZDateTime.from(
              alarm.at, alarm.repeat == AlarmRepeat.once ? tz.UTC : location),
          notificationDetails: details(),
          androidScheduleMode: mode,
          matchDateTimeComponents: switch (alarm.repeat) {
            AlarmRepeat.once => null,
            AlarmRepeat.daily => DateTimeComponents.time,
            AlarmRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
          },
        );
      }
    }

    // Only after all reminders themselves, and the next ones first: beyond
    // its limit Android refuses every further alarm.
    repeats.sort((a, b) => a.repeat.at.compareTo(b.repeat.at));
    for (final (:profile, :minutes, :repeat)
        in repeats.take(math.max(0, _maxAlarms - id))) {
      await _plugin.zonedSchedule(
        id: id++,
        title: l10n.reminderTitle,
        body: l10n.reminderRepeated(profile.name, l10n.timeText(repeat.due)),
        payload: '${profile.id}',
        scheduledDate: tz.TZDateTime.from(repeat.at, tz.UTC),
        // Each makes room for the next. The reminder itself stays, in case
        // the phone holds back those that follow.
        notificationDetails: details(
            timeoutAfter: Duration(minutes: minutes).inMilliseconds),
        androidScheduleMode: mode,
      );
    }
  }
}
