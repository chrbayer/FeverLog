import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../theme/app_theme.dart';

class ProfileAvatar extends StatelessWidget {
  final Profile profile;
  final double radius;

  const ProfileAvatar(this.profile, {super.key, this.radius = 20});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CircleAvatar(
          radius: radius,
          backgroundColor: profileColor(profile.colorIndex),
          foregroundColor: Colors.white,
          child: Text(profile.name.characters.first.toUpperCase()),
        ),
      );
}
