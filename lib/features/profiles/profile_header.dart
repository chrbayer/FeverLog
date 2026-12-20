import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import 'profile_avatar.dart';

/// Whose entry this is matters most at night with two sick children.
class ProfileHeader extends StatelessWidget {
  final Profile profile;

  const ProfileHeader(this.profile, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            ProfileAvatar(profile, radius: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(profile.name,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ],
        ),
      );
}
