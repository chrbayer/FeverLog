import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/measurement_site.dart';
import '../../domain/preferences.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import 'backup_actions.dart';

/// Set by the build script; empty in a plain `flutter run`.
const appVersion = String.fromEnvironment('FEVERLOG_VERSION');

const _correctionStep = 10;
const _correctionLimit = 150;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final preferences =
        ref.watch(preferencesProvider).value ?? const Preferences();
    final settings = ref.read(settingsRepositoryProvider);
    final backup = BackupActions(context, ref);

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(text,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          children: [
            header(l10n.unit),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<TemperatureUnit>(
                segments: [
                  for (final unit in TemperatureUnit.values)
                    ButtonSegment(
                        value: unit, label: Text(l10n.unitSymbol(unit))),
                ],
                selected: {preferences.unit},
                onSelectionChanged: (s) => settings.setUnit(s.single),
              ),
            ),
            header(l10n.temperature),
            SwitchListTile(
              title: Text(l10n.correction),
              subtitle: Text(l10n.correctionHint),
              value: preferences.correctionEnabled,
              onChanged: settings.setCorrectionEnabled,
            ),
            if (preferences.correctionEnabled)
              for (final site in MeasurementSite.values)
                _CorrectionTile(
                  site: site,
                  centi: preferences.corrections[site]!,
                  unit: preferences.unit,
                  onChanged: (v) => settings.setCorrection(site, v),
                ),
            header(l10n.backup),
            ListTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: Text(l10n.backupExport),
              subtitle: Text([
                switch (preferences.lastBackupAt) {
                  final at? => l10n.backupLast(l10n.dateTimeText(at)),
                  null => l10n.backupNever,
                },
                l10n.backupPlain,
              ].join('\n')),
              onTap: backup.export,
            ),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(l10n.backupImport),
              onTap: backup.import,
            ),
            if (appVersion.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.version(appVersion),
                    style: theme.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _CorrectionTile extends StatelessWidget {
  final MeasurementSite site;
  final int centi;
  final TemperatureUnit unit;
  final ValueChanged<int> onChanged;

  const _CorrectionTile({
    required this.site,
    required this.centi,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A difference converts by the factor alone, without the 32 degrees.
    final degrees = unit == TemperatureUnit.celsius ? centi / 100 : centi / 100 * 9 / 5;
    final number =
        NumberFormat(centi == 0 ? '0.0' : '+0.0;-0.0', l10n.localeName)
            .format(degrees);
    return ListTile(
      title: Text(l10n.siteName(site)),
      // Otherwise switching the correction on seems to do nothing.
      subtitle: centi == 0 ? Text(l10n.correctionNone) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            tooltip: l10n.decrease(l10n.siteName(site)),
            onPressed: centi <= -_correctionLimit
                ? null
                : () => onChanged(centi - _correctionStep),
          ),
          Text('$number ${l10n.unitSymbol(unit)}'),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.increase(l10n.siteName(site)),
            onPressed: centi >= _correctionLimit
                ? null
                : () => onChanged(centi + _correctionStep),
          ),
        ],
      ),
    );
  }
}
