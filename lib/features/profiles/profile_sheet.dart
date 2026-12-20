import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import 'profile_avatar.dart';
import 'profile_editor_screen.dart';

Future<void> showProfileSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ProfileSheet(),
    );

class _ProfileSheet extends ConsumerWidget {
  const _ProfileSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profiles = ref.watch(profilesProvider).value ?? const <Profile>[];
    final active = ref.watch(activeProfileProvider);
    final defaultId = ref.watch(preferencesProvider).value?.defaultProfileId;

    void edit(Profile? profile) {
      final navigator = Navigator.of(context)..pop();
      navigator.push(MaterialPageRoute(
          builder: (_) => ProfileEditorScreen(profile: profile)));
    }

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final profile in profiles)
            ListTile(
              leading: ProfileAvatar(profile),
              title: Text(profile.name),
              subtitle:
                  profile.id == defaultId ? Text(l10n.defaultProfile) : null,
              selected: profile.id == active?.id,
              trailing: IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.editProfile,
                onPressed: () => edit(profile),
              ),
              onTap: () {
                ref.read(selectedProfileProvider.notifier).select(profile.id);
                Navigator.pop(context);
              },
            ),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.add)),
            title: Text(l10n.newProfile),
            onTap: () => edit(null),
          ),
        ],
      ),
    );
  }
}
