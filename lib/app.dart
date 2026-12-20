import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'theme/app_theme.dart';

class FeverLogApp extends StatelessWidget {
  final Widget home;

  const FeverLogApp({super.key, required this.home});

  @override
  Widget build(BuildContext context) => MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        home: home,
      );
}
