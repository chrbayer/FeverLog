import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/medication_kind.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../common/date_time_buttons.dart';
import '../common/save_bar.dart';
import '../common/undo_snack_bar.dart';
import '../profiles/profile_header.dart';

const _suggestionCount = 5;

/// Records a medication for [profile], or edits [medication]. [previous] are
/// the recorded ones, newest first, offered for repeating.
class MedicationEditorScreen extends ConsumerStatefulWidget {
  final Profile profile;
  final Medication? medication;
  final List<Medication> previous;

  const MedicationEditorScreen({
    super.key,
    required this.profile,
    this.medication,
    this.previous = const [],
  });

  @override
  ConsumerState<MedicationEditorScreen> createState() =>
      _MedicationEditorScreenState();
}

class _MedicationEditorScreenState
    extends ConsumerState<MedicationEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.medication?.name);
  late final _dose = TextEditingController(text: widget.medication?.dose);
  late final _note = TextEditingController(text: widget.medication?.note);
  late MedicationKind _kind =
      widget.medication?.kind ?? MedicationKind.antipyretic;
  late DateTime _at = widget.medication == null
      ? DateTime.now()
      : DateTime.fromMillisecondsSinceEpoch(widget.medication!.takenAtMs);
  bool _inFuture = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _note.dispose();
    super.dispose();
  }

  /// What was given before comes with its dose; without any, two common
  /// names and no dose: how much is right is not for the app to say.
  List<({String name, MedicationKind kind, String dose})> _suggestions(
      AppLocalizations l10n) {
    final latest = <String, Medication>{};
    for (final m in widget.previous) {
      latest.putIfAbsent(m.name.toLowerCase(), () => m);
    }
    if (latest.isEmpty) {
      return [
        for (final name in [l10n.paracetamol, l10n.ibuprofen])
          (name: name, kind: MedicationKind.antipyretic, dose: ''),
      ];
    }
    return [
      for (final m in latest.values.take(_suggestionCount))
        (name: m.name, kind: m.kind, dose: m.dose),
    ];
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _inFuture = _at.isAfter(DateTime.now()));
    if (!_form.currentState!.validate() || _inFuture) return;
    setState(() => _busy = true);
    final repository = ref.read(medicationRepositoryProvider);
    final navigator = Navigator.of(context);
    if (widget.medication case final medication?) {
      await repository.update(medication.copyWith(
        takenAtMs: _at.millisecondsSinceEpoch,
        name: _name.text.trim(),
        kind: _kind,
        dose: _dose.text.trim(),
        note: _note.text.trim(),
      ));
    } else {
      await repository.add(MedicationsCompanion.insert(
        profileId: widget.profile.id,
        takenAtMs: _at.millisecondsSinceEpoch,
        name: _name.text.trim(),
        kind: _kind,
        dose: Value(_dose.text.trim()),
        note: Value(_note.text.trim()),
      ));
    }
    navigator.pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(medicationRepositoryProvider);
    final medication = widget.medication!;
    await repository.delete(medication.id);
    navigator.pop();
    showUndoSnackBar(messenger,
        message: l10n.medicationDeleted,
        undoLabel: l10n.undo,
        onUndo: () => repository.restore(medication));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.medication == null
            ? l10n.newMedication
            : l10n.editMedication),
        actions: [
          if (widget.medication != null)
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
              if (widget.medication == null)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in _suggestions(l10n))
                      ActionChip(
                        label: Text(
                            [s.name, if (s.dose.isNotEmpty) s.dose].join(' · ')),
                        onPressed: () => setState(() {
                          _name.text = s.name;
                          _dose.text = s.dose;
                          _kind = s.kind;
                        }),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.medication),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? l10n.nameMissing : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dose,
                decoration: InputDecoration(
                    labelText: l10n.dose, hintText: l10n.doseHint),
              ),
              const SizedBox(height: 16),
              DateTimeButtons(
                value: _at,
                onChanged: (at) => setState(() {
                  _at = at;
                  _inFuture = at.isAfter(DateTime.now());
                }),
                errorText: _inFuture ? l10n.timeInFuture : null,
              ),
              const SizedBox(height: 16),
              Text(l10n.kind, style: theme.textTheme.labelLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (final kind in MedicationKind.values)
                    ChoiceChip(
                      label: Text(l10n.kindName(kind)),
                      selected: kind == _kind,
                      onSelected: (_) => setState(() => _kind = kind),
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
