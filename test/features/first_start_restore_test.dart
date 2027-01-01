import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/repositories/backup_repository.dart';
import 'package:feverlog/data/repositories/profile_repository.dart';
import 'package:feverlog/data/repositories/settings_repository.dart';
import 'package:feverlog/domain/reminder.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/features/settings/resume_restore.dart';
import 'package:feverlog/platform/reminder_scheduler.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Scheduler implements ReminderScheduler {
  final bool allowed;
  int asked = 0;

  _Scheduler(this.allowed);

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    asked++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

AppDatabase _database() {
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
      closeStreamsSynchronously: true));
  addTearDown(db.close);
  return db;
}

void main() {
  Future<String> backup(ReminderMode mode) async {
    final db = _database();
    final id = await ProfileRepository(db)
        .create(name: 'Mia', colorIndex: 1, birthDate: null);
    await SettingsRepository(db).setReminder(id, ReminderConfig(mode: mode));
    return BackupRepository(db).export();
  }

  for (final (what, mode, allowed, asked) in [
    ('asks for the missing permission', ReminderMode.fixedTimes, false, 1),
    ('does not ask when allowed', ReminderMode.fixedTimes, true, 0),
    ('does not ask without a reminder', ReminderMode.off, false, 0),
  ]) {
    testWidgets('a backup restored on the first start $what', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final file = utf8.encode(await backup(mode));
      const channel = MethodChannel('com.chrbayer.feverlog/system');
      Uint8List? picked;
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async => picked);
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final db = _database();
      final scheduler = _Scheduler(allowed);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          reminderSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const FeverLogApp(home: HomeScreen()),
      ));
      await tester.pumpAndSettle();

      // Giving up, or a wrong file, leaves the first screen as it was.
      final restore = find.text('Sicherung einspielen');
      await tester.tap(restore);
      await tester.pumpAndSettle();
      picked = utf8.encode('{}');
      await tester.tap(restore);
      await tester.pumpAndSettle();
      expect(find.textContaining('keine lesbare'), findsOneWidget);
      expect(await db.select(db.profiles).get(), isEmpty);

      picked = file;
      await tester.tap(restore);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(restore, findsNothing);
      // Depending on the time of day also on the card of an overdue reading.
      expect(find.widgetWithText(AppBar, 'Mia'), findsOneWidget);
      expect(scheduler.asked, asked);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }

  for (final (existing, asks) in [(false, false), (true, true)]) {
    testWidgets('a file picked while the app was closed (profile: $existing)',
        (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final file = utf8.encode(await backup(ReminderMode.off));
      const channel = MethodChannel('com.chrbayer.feverlog/system');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async => call.method == 'pickedDocument' ? file : null);
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final db = _database();
      if (existing) {
        await ProfileRepository(db)
            .create(name: 'Paul', colorIndex: 1, birthDate: null);
      }
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const FeverLogApp(home: ResumeRestore(child: HomeScreen())),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), asks ? findsOneWidget : findsNothing);
      if (asks) {
        expect(find.text('Paul'), findsOneWidget);
        await tester.tap(find.text('Ersetzen'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('Paul'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
}
