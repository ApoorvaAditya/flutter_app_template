import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:template/app/app_router.dart';
import 'package:template/l10n/l10n.dart';
import 'package:template/theme/app_theme.dart';

/// Root widget: theme, localization and routing.
class App extends StatefulWidget {
  /// Creates the app.
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => context.l10n.appTitle,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    highContrastTheme: AppTheme.highContrastLight(),
    highContrastDarkTheme: AppTheme.highContrastDark(),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _router,
  );
}
