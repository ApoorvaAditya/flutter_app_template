import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/value_objects/language_code.dart';
import 'package:template/features/settings/domain/value_objects/locale_preference.dart';
import 'package:template/features/settings/domain/value_objects/theme_preference.dart';
import 'package:template/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:template/features/settings/presentation/l10n/settings_presentation.dart';
import 'package:template/l10n/l10n.dart';
import 'package:template/theme/theme_context.dart';

/// Theme and language preferences. Uses the app-wide [SettingsBloc] provided
/// above `MaterialApp`.
class SettingsPage extends StatelessWidget {
  /// Creates the settings page.
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsTitle)),
    body: BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          current is SettingsReady &&
          current.failure.isSome() &&
          previous != current,
      listener: (context, state) => switch (state) {
        SettingsReady(:final failure) => failure.match(
          () {},
          (f) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(f.message(context.l10n)))),
        ),
        SettingsInitial() => null,
      },
      builder: (context, state) => switch (state) {
        SettingsInitial() => const SizedBox.shrink(),
        SettingsReady(:final settings) => _SettingsList(settings: settings),
      },
    ),
  );
}

class _SettingsList extends StatelessWidget {
  const new({required this.settings});

  final AppSettings settings;

  /// One option per shipped translation, named in its own language.
  static final List<({LocalePreference preference, Locale locale})> _languages =
      [
        for (final locale in AppLocalizations.supportedLocales)
          if (LanguageCode.create(locale.languageCode).toOption() case Some(
            value: final code,
          ))
            (preference: LocalePreference.language(code), locale: locale),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SettingsBloc>();
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.symmetric(vertical: context.spacing.sm),
        children: [
          _SectionHeader(l10n.settingsThemeSection),
          RadioGroup<ThemePreference>(
            groupValue: settings.theme,
            onChanged: (theme) => theme == null
                ? null
                : bloc.add(SettingsEvent.themeChanged(theme)),
            child: Column(
              children: [
                for (final theme in ThemePreference.values)
                  RadioListTile<ThemePreference>(
                    value: theme,
                    title: Text(theme.label(l10n)),
                  ),
              ],
            ),
          ),
          const Divider(),
          _SectionHeader(l10n.settingsLanguageSection),
          RadioGroup<LocalePreference>(
            groupValue: settings.locale,
            onChanged: (locale) => locale == null
                ? null
                : bloc.add(SettingsEvent.localeChanged(locale)),
            child: Column(
              children: [
                RadioListTile<LocalePreference>(
                  value: const LocalePreference.system(),
                  title: Text(l10n.settingsLanguageSystem),
                ),
                for (final language in _languages)
                  RadioListTile<LocalePreference>(
                    value: language.preference,
                    title: _LanguageName(language.locale),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A language's name written in that language, tagged with its locale so
/// screen readers pronounce it correctly.
class _LanguageName extends StatelessWidget {
  const new(this.locale);

  final Locale locale;

  @override
  Widget build(BuildContext context) =>
      Text(lookupAppLocalizations(locale).languageName, locale: locale);
}

class _SectionHeader extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      context.spacing.md,
      context.spacing.md,
      context.spacing.md,
      context.spacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colorScheme.primary,
        ),
      ),
    ),
  );
}
