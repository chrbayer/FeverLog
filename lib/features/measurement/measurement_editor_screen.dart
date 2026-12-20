import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/measurement_site.dart';
import '../../domain/temperature.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../profiles/profile_avatar.dart';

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

  @override
  ConsumerState<MeasurementEditorScreen> createState() =>
      _MeasurementEditorScreenState();
}

class _MeasurementEditorScreenState
    extends ConsumerState<MeasurementEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _temperature = TextEditingController();
  late final String _initialTemperature;
  late final _note = TextEditingController(text: widget.measurement?.note);
  late MeasurementSite _site = (widget.measurement ?? widget.previous)?.site ??
      MeasurementSite.ear;
  late MeasurementMethod _method =
      (widget.measurement ?? widget.previous)?.method ?? _site.usualMethod;
  late DateTime _at = widget.measurement == null
      ? DateTime.now()
      : DateTime.fromMillisecondsSinceEpoch(widget.measurement!.measuredAtMs);
  bool _initialized = false;
  bool _inFuture = false;
  bool _busy = false;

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
    _temperature.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _at.isAfter(now) ? now : _at,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    _setTime(DateTime(
        picked.year, picked.month, picked.day, _at.hour, _at.minute));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(_at));
    if (picked == null || !mounted) return;
    _setTime(
        DateTime(_at.year, _at.month, _at.day, picked.hour, picked.minute));
  }

  void _setTime(DateTime at) => setState(() {
        _at = at;
        _inFuture = at.isAfter(DateTime.now());
      });

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _inFuture = _at.isAfter(DateTime.now()));
    if (!_form.currentState!.validate() || _inFuture) return;
    setState(() => _busy = true);
    final repository = ref.read(measurementRepositoryProvider);
    final navigator = Navigator.of(context);
    final centi = parseTemperature(_temperature.text, widget.unit)!;

    if (widget.measurement case final measurement?) {
      await repository.update(measurement.copyWith(
        measuredAtMs: _at.millisecondsSinceEpoch,
        // Untouched text must not round a value entered in the other unit.
        centiCelsius: _temperature.text == _initialTemperature
            ? measurement.centiCelsius
            : centi,
        site: _site,
        method: _method,
        note: _note.text.trim(),
      ));
    } else {
      await repository.add(MeasurementsCompanion.insert(
        profileId: widget.profile.id,
        measuredAtMs: _at.millisecondsSinceEpoch,
        centiCelsius: centi,
        site: _site,
        method: _method,
        note: Value(_note.text.trim()),
      ));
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
    messenger.showSnackBar(SnackBar(
      content: Text(l10n.measurementDeleted),
      persist: false,
      duration: const Duration(seconds: 10),
      action: SnackBarAction(
        label: l10n.undo,
        onPressed: () => repository.restore(measurement),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final unit = widget.unit;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.measurement == null
            ? l10n.newMeasurement
            : l10n.editMeasurement),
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
              // Whose reading this is matters most at night with two sick
              // children.
              Row(
                children: [
                  ProfileAvatar(widget.profile, radius: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(widget.profile.name,
                        style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _temperature,
                autofocus: widget.measurement == null,
                textAlign: TextAlign.center,
                style: theme.textTheme.displayMedium,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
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
                            l10n.temperatureText(maxCentiCelsius, unit))
                        : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(l10n.dateText(_at),
                          semanticsLabel: '${l10n.date} ${l10n.dateText(_at)}'),
                      onPressed: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule),
                      label: Text(l10n.timeText(_at),
                          semanticsLabel: '${l10n.time} ${l10n.timeText(_at)}'),
                      onPressed: _pickTime,
                    ),
                  ),
                ],
              ),
              if (_inFuture)
                Text(l10n.timeInFuture,
                    style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 16),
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
              const SizedBox(height: 16),
              Text(l10n.method, style: theme.textTheme.labelLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (final method in MeasurementMethod.values)
                    ChoiceChip(
                      label: Text(l10n.methodName(method)),
                      selected: method == _method,
                      onSelected: (_) => setState(() => _method = method),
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
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Padding(
          // Keeps the button above the keyboard, within reach of the thumb.
          padding:
              EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            onPressed: _busy ? null : _save,
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            child: Text(l10n.save),
          ),
        ),
      ),
    );
  }
}
