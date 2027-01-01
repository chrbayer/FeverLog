import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/measurement_site.dart';
import '../../domain/symptom.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../common/date_time_buttons.dart';
import '../common/open_keyboard.dart';
import '../common/save_bar.dart';
import '../common/undo_snack_bar.dart';
import '../reminder/skip_reminder.dart';
import '../profiles/profile_header.dart';

/// Records a measurement for [profile], or edits [measurement]. [previous]
/// is the latest one and preselects site and method.
class MeasurementEditorScreen extends ConsumerStatefulWidget {
  final Profile profile;
  final TemperatureUnit unit;
  final Measurement? measurement;
  final Measurement? previous;

  const MeasurementEditorScreen({
    super.key,
    required this.profile,
    required this.unit,
    this.measurement,
    this.previous,
  });

  /// How many editors for a new reading are open, so that a reminder tapped
  /// again does not stack a second one on top.
  static int openForNew = 0;

  /// The clock a new reading follows; tests move it on.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @override
  ConsumerState<MeasurementEditorScreen> createState() =>
      _MeasurementEditorScreenState();
}

class _MeasurementEditorScreenState
    extends ConsumerState<MeasurementEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _temperature = TextEditingController();
  final _temperatureFocus = FocusNode();
  late final String _initialTemperature;
  late final _note = TextEditingController(text: widget.measurement?.note);
  late MeasurementSite _site =
      (widget.measurement ?? widget.previous)?.site ?? MeasurementSite.ear;
  late MeasurementMethod _method =
      (widget.measurement ?? widget.previous)?.method ?? _site.usualMethod;
  late final Set<Symptom> _symptoms = Symptom.decode(
    widget.measurement?.symptoms ?? '',
  );
  late DateTime _at = widget.measurement == null
      ? MeasurementEditorScreen.now()
      : DateTime.fromMillisecondsSinceEpoch(widget.measurement!.measuredAtMs);
  /// A new reading follows the clock until the time is set by hand: taking
  /// a temperature can take longer than a minute.
  Timer? _ticker;
  bool _initialized = false;
  bool _inFuture = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.measurement == null) {
      MeasurementEditorScreen.openForNew++;
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        final now = MeasurementEditorScreen.now();
        if (now.minute != _at.minute || now.hour != _at.hour) {
          setState(() => _at = now);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _initialTemperature = switch (widget.measurement) {
      final m? => context.l10n.temperatureNumber(m.centiCelsius, widget.unit),
      null => '',
    };
    _temperature.text = _initialTemperature;
  }

  @override
  void dispose() {
    if (widget.measurement == null) MeasurementEditorScreen.openForNew--;
    _ticker?.cancel();
    _temperature.dispose();
    _temperatureFocus.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setTime(DateTime at) => setState(() {
    _ticker?.cancel();
    _ticker = null;
    _at = at;
    _inFuture = at.isAfter(MeasurementEditorScreen.now());
  });

  Future<void> _save() async {
    if (_busy) return;
    if (_ticker != null) _at = MeasurementEditorScreen.now();
    setState(() => _inFuture = _at.isAfter(MeasurementEditorScreen.now()));
    if (!_form.currentState!.validate() || _inFuture) return;
    setState(() => _busy = true);
    final repository = ref.read(measurementRepositoryProvider);
    final navigator = Navigator.of(context);
    final centi = parseTemperature(_temperature.text, widget.unit)!;

    if (widget.measurement case final measurement?) {
      await repository.update(
        measurement.copyWith(
          measuredAtMs: _at.millisecondsSinceEpoch,
          // Untouched text must not round a value entered in the other unit.
          centiCelsius: _temperature.text == _initialTemperature
              ? measurement.centiCelsius
              : centi,
          site: _site,
          method: _method,
          note: _note.text.trim(),
          symptoms: Symptom.encode(_symptoms),
        ),
      );
    } else {
      // Not through a provider: one nobody watches would never answer.
      final previous = await repository.latestFor(widget.profile.id);
      await repository.add(
        MeasurementsCompanion.insert(
          profileId: widget.profile.id,
          measuredAtMs: _at.millisecondsSinceEpoch,
          centiCelsius: centi,
          site: _site,
          method: _method,
          note: Value(_note.text.trim()),
          symptoms: Value(Symptom.encode(_symptoms)),
        ),
      );
      if (mounted) {
        await offerToKeepReminder(
          context,
          ref,
          profileId: widget.profile.id,
          reading: _at,
          previous: previous == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(previous.measuredAtMs),
        );
      }
    }
    navigator.pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(measurementRepositoryProvider);
    final measurement = widget.measurement!;
    await repository.delete(measurement.id);
    navigator.pop();
    showUndoSnackBar(
      messenger,
      message: l10n.measurementDeleted,
      undoLabel: l10n.undo,
      onUndo: () => repository.restore(measurement),
    );
  }

  Widget _temperatureField() {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final unit = widget.unit;
    return TextFormField(
    controller: _temperature,
    focusNode: _temperatureFocus,
    autofocus: widget.measurement == null,
    textAlign: TextAlign.center,
    style: theme.textTheme.displayMedium,
    keyboardType: const TextInputType.numberWithOptions(
      decimal: true,
    ),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
      LengthLimitingTextInputFormatter(6),
    ],
    textInputAction: TextInputAction.done,
    onFieldSubmitted: (_) => _save(),
    decoration: InputDecoration(
      labelText: l10n.temperature,
      suffixText: l10n.unitSymbol(unit),
    ),
    validator: (value) =>
        parseTemperature(value ?? '', unit) == null
        ? l10n.temperatureInvalid(
            l10n.temperatureNumber(minCentiCelsius, unit),
            l10n.temperatureText(maxCentiCelsius, unit),
          )
        : null,
  );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.measurement == null
              ? l10n.newMeasurement
              : l10n.editMeasurement,
        ),
        actions: [
          if (widget.measurement != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.delete,
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ProfileHeader(widget.profile),
              if (widget.measurement == null)
                OpenKeyboard(
                  focusNode: _temperatureFocus,
                  child: _temperatureField(),
                )
              else
                _temperatureField(),
              const SizedBox(height: 16),
              DateTimeButtons(
                value: _at,
                onChanged: _setTime,
                errorText: _inFuture ? l10n.timeInFuture : null,
              ),
              const SizedBox(height: 8),
              // Usually the same as last time, so it stays folded away.
              ExpansionTile(
                initiallyExpanded:
                    widget.measurement == null && widget.previous == null,
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                shape: const Border(),
                collapsedShape: const Border(),
                leading: const Icon(Icons.place_outlined),
                title: Text(
                  l10n.siteSummary(
                    l10n.siteName(_site),
                    l10n.methodName(_method),
                  ),
                ),
                children: [
                  Text(l10n.site, style: theme.textTheme.labelLarge),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final site in MeasurementSite.values)
                        ChoiceChip(
                          label: Text(l10n.siteName(site)),
                          selected: site == _site,
                          onSelected: (_) => setState(() {
                            _site = site;
                            _method = site.usualMethod;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.method, style: theme.textTheme.labelLarge),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final method in MeasurementMethod.values)
                        ChoiceChip(
                          label: Text(l10n.methodName(method)),
                          selected: method == _method,
                          onSelected: (_) =>
                              setState(() => _method = method),
                        ),
                    ],
                  ),
                ],
              ),
              Text(l10n.symptoms, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final symptom in Symptom.values)
                    FilterChip(
                      label: Text(l10n.symptomName(symptom)),
                      // A check mark would widen the chip and reflow the rest.
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      selected: _symptoms.contains(symptom),
                      onSelected: (on) => setState(
                        () => on
                            ? _symptoms.add(symptom)
                            : _symptoms.remove(symptom),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.note),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SaveBar(onPressed: _busy ? null : _save),
    );
  }
}
