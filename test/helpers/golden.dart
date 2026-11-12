import 'package:material_ui/material_ui.dart';
import 'package:template/l10n/l10n.dart';
import 'package:template/theme/app_theme.dart';

/// Phone-sized frame for screen goldens.
const Size goldenPhoneSize = Size(390, 720);

/// Wraps a screen for a golden scenario with the app's localizations and
/// [theme] (alchemist only provides a bare `MaterialApp`).
Widget goldenScreen(Widget child, {ThemeData? theme}) => SizedBox.fromSize(
  size: goldenPhoneSize,
  child: Localizations(
    locale: const Locale('en'),
    delegates: appLocalizationsDelegates,
    child: Theme(data: theme ?? AppTheme.light(), child: child),
  ),
);
