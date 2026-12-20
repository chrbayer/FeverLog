import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

const _minPasswordLength = 8;

/// How to write the backup; a null password means not encrypted.
typedef BackupChoice = ({String? password});

Future<BackupChoice?> showBackupExportDialog(BuildContext context) =>
    showDialog<BackupChoice>(
        context: context, builder: (_) => const _ExportDialog());

Future<String?> showBackupPasswordDialog(BuildContext context,
        {required bool wrong}) =>
    showDialog<String>(
        context: context, builder: (_) => _PasswordDialog(wrong: wrong));

class _ExportDialog extends StatefulWidget {
  const _ExportDialog();

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _encrypt = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop<BackupChoice>(
        context, (password: _encrypt ? _password.text : null));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.backupExport),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.backupEncrypt),
              subtitle: Text(
                  _encrypt ? l10n.backupPasswordWarning : l10n.backupPlain),
              value: _encrypt,
              onChanged: (value) => setState(() => _encrypt = value),
            ),
            if (_encrypt) ...[
              const SizedBox(height: 8),
              PasswordField(
                controller: _password,
                label: l10n.password,
                validator: (value) => (value ?? '').length < _minPasswordLength
                    ? l10n.passwordTooShort(_minPasswordLength)
                    : null,
              ),
              const SizedBox(height: 8),
              PasswordField(
                label: l10n.passwordRepeat,
                validator: (value) => value != _password.text
                    ? l10n.passwordMismatch
                    : null,
                onSubmitted: _submit,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        TextButton(onPressed: _submit, child: Text(l10n.backupCreate)),
      ],
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  final bool wrong;

  const _PasswordDialog({required this.wrong});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _password.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.backupEncrypted),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.wrong)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(l10n.backupWrongPassword,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          PasswordField(
              controller: _password,
              label: l10n.password,
              autofocus: true,
              onSubmitted: _submit),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        TextButton(onPressed: _submit, child: Text(l10n.open)),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final bool autofocus;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onSubmitted;

  const PasswordField({
    super.key,
    this.controller,
    required this.label,
    this.autofocus = false,
    this.validator,
    this.onSubmitted,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        autofocus: widget.autofocus,
        obscureText: _hidden,
        enableSuggestions: false,
        autocorrect: false,
        validator: widget.validator,
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
        decoration: InputDecoration(
          labelText: widget.label,
          errorMaxLines: 3,
          suffixIcon: IconButton(
            icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
            tooltip:
                _hidden ? context.l10n.passwordShow : context.l10n.passwordHide,
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      );
}
