import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Keeps the button above the keyboard, within reach of the thumb.
class SaveBar extends StatelessWidget {
  final VoidCallback? onPressed;

  const SaveBar({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            child: Text(context.l10n.save),
          ),
        ),
      );
}
