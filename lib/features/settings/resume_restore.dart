import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../platform/open_document.dart';
import '../../providers.dart';
import 'backup_actions.dart';

/// Goes on restoring a backup if Android closed the app while the user was
/// still picking the file. Otherwise the choice would be lost in silence.
class ResumeRestore extends ConsumerStatefulWidget {
  final Widget child;

  const ResumeRestore({super.key, required this.child});

  @override
  ConsumerState<ResumeRestore> createState() => _ResumeRestoreState();
}

class _ResumeRestoreState extends ConsumerState<ResumeRestore> {
  @override
  void initState() {
    super.initState();
    unawaited(_resume());
  }

  Future<void> _resume() async {
    final profiles = await ref.read(profilesProvider.future);
    if (!mounted) return;
    await BackupActions(context, ref)
        .import(firstRun: profiles.isEmpty, open: pickedDocument);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
