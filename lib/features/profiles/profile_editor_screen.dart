import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../settings/backup_actions.dart';

/// Creates a profile, or edits [profile]. With [firstRun] it is the whole
/// app until a profile exists, so it does not navigate.
class ProfileEditorScreen extends ConsumerStatefulWidget {
  final Profile? profile;
  final bool firstRun;

  const ProfileEditorScreen({super.key, this.profile, this.firstRun = false});

  @override
  ConsumerState<ProfileEditorScreen> createState() =>
      _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends ConsumerState<ProfileEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile?.name);
  late int _color = widget.profile?.colorIndex ??
      (ref.read(profilesProvider).value?.length ?? 0) % profileColors.length;
  late DateTime? _birthDate =
      DateTime.tryParse(widget.profile?.birthDate ?? '');
  late final bool _wasDefault = widget.firstRun ||
      (widget.profile != null &&
          widget.profile!.id ==
              ref.read(preferencesProvider).value?.defaultProfileId);
  late bool _isDefault = _wasDefault;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final repository = ref.read(profileRepositoryProvider);
    final settings = ref.read(settingsRepositoryProvider);
    final selection = ref.read(selectedProfileProvider.notifier);
    final navigator = Navigator.of(context);
    final name = _name.text.trim();
    final birthDate = _birthDate?.toIso8601String().substring(0, 10);

    final int id;
    if (widget.profile case final profile?) {
      id = profile.id;
      await repository.update(profile.copyWith(
          name: name, colorIndex: _color, birthDate: Value(birthDate)));
    } else {
      id = await repository.create(
          name: name, colorIndex: _color, birthDate: birthDate);
      selection.select(id);
    }
    if (_isDefault) await settings.setDefaultProfile(id);
    if (!widget.firstRun) navigator.pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final profile = widget.profile!;
    final repository = ref.read(profileRepositoryProvider);
    final count = await repository.measurementCount(profile.id);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProfileTitle(profile.name)),
        content: Text(l10n.deleteProfileBody(count)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final navigator = Navigator.of(context);
    await repository.delete(profile.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.profile == null ? l10n.newProfile : l10n.editProfile),
        actions: [
          if (widget.profile != null)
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
              if (widget.firstRun) ...[
                Text(l10n.firstProfileHint),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.settings_backup_restore),
                    label: Text(l10n.backupImport),
                    onPressed: _busy
                        ? null
                        : () =>
                            BackupActions(context, ref).import(firstRun: true),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _name,
                autofocus: widget.profile == null,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l10n.name),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? l10n.nameMissing : null,
              ),
              const SizedBox(height: 16),
              Text(l10n.color, style: Theme.of(context).textTheme.labelLarge),
              Wrap(
                children: [
                  for (var i = 0; i < profileColors.length; i++)
                    IconButton(
                      tooltip: l10n.colorNumber(i + 1),
                      isSelected: i == _color,
                      onPressed: () => setState(() => _color = i),
                      icon: CircleAvatar(
                        backgroundColor: profileColors[i],
                        child: i == _color
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cake_outlined),
                title: Text(l10n.birthDate),
                subtitle: _birthDate == null
                    ? null
                    : Text(l10n.dateText(_birthDate!)),
                trailing: _birthDate == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: l10n.remove,
                        onPressed: () => setState(() => _birthDate = null),
                      ),
                onTap: _pickBirthDate,
              ),
              // There is always one default: it moves by choosing another.
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.defaultProfile),
                subtitle: Text(l10n.defaultProfileHint),
                value: _isDefault,
                onChanged: _wasDefault
                    ? null
                    : (value) => setState(() => _isDefault = value),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
