import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:feverlog/app.dart';
import 'package:feverlog/data/db/app_database.dart';
import 'package:feverlog/data/repositories/settings_repository.dart';
import 'package:feverlog/domain/measurement_site.dart';
import 'package:feverlog/features/home/home_screen.dart';
import 'package:feverlog/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the estimate appears next to the reading', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
        closeStreamsSynchronously: true));
    addTearDown(db.close);
    final id = await db.into(db.profiles).insert(
        ProfilesCompanion.insert(name: 'A', colorIndex: 0, createdAtMs: 0));
    for (final (site, ms) in [
      (MeasurementSite.ear, 2000),
      (MeasurementSite.armpit, 1000),
    ]) {
      await db.into(db.measurements).insert(MeasurementsCompanion.insert(
          profileId: id,
          measuredAtMs: ms,
          centiCelsius: 3800,
          site: site,
          method: site.usualMethod));
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const FeverLogApp(home: HomeScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('geschätzt'), findsNothing);

    final settings = SettingsRepository(db);
    await settings.setCorrectionEnabled(true);
    await tester.pumpAndSettle();
    // Only the armpit has a value of its own to begin with.
    expect(find.textContaining('geschätzt 38,5 °C'), findsOneWidget);
    expect(find.textContaining('geschätzt'), findsOneWidget);

    await settings.setCorrection(MeasurementSite.ear, 20);
    await tester.pumpAndSettle();
    // The latest card and its row in the list.
    expect(find.textContaining('geschätzt 38,2 °C'), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
