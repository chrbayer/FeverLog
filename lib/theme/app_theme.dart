import 'package:material_ui/material_ui.dart';

import '../domain/temperature.dart';

const _seed = Color(0xFF00696E);

ThemeData buildAppTheme(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
      inputDecorationTheme:
          const InputDecorationTheme(border: OutlineInputBorder()),
      snackBarTheme:
          const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );

/// All of them dark enough to carry a white initial.
const profileColors = <Color>[
  Color(0xFF2D6CDF),
  Color(0xFFB45309),
  Color(0xFF15803D),
  Color(0xFF9333EA),
  Color(0xFFC93636),
  Color(0xFF0E7490),
  Color(0xFF7C5A10),
  Color(0xFFC02677),
];

Color profileColor(int index) => profileColors[index % profileColors.length];

/// Always shown next to the level's name, never as the only signal.
Color levelColor(FeverLevel level) => switch (level) {
      FeverLevel.none => const Color(0xFF2E9E5B),
      FeverLevel.elevated => const Color(0xFFE0A800),
      FeverLevel.fever => const Color(0xFFE2711D),
      FeverLevel.high => const Color(0xFFD03434),
    };
