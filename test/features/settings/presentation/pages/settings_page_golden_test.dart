import 'package:alchemist/alchemist.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/value_objects/theme_preference.dart';
import 'package:template/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:template/features/settings/presentation/pages/settings_page.dart';
import 'package:template/theme/app_theme.dart';

import '../../../../helpers/golden.dart';
import '../../helpers.dart';

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc;

Widget _page(AppSettings settings, {ThemeData? theme}) {
  final bloc = _MockSettingsBloc();
  whenListen(
    bloc,
    const Stream<SettingsState>.empty(),
    initialState: SettingsState.ready(settings),
  );
  return goldenScreen(
    BlocProvider<SettingsBloc>.value(value: bloc, child: const SettingsPage()),
    theme: theme,
  );
}

Future<void> main() async {
  await goldenTest(
    'SettingsPage',
    fileName: 'settings_page',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'defaults / light',
          child: _page(AppSettings.defaults),
        ),
        GoldenTestScenario(
          name: 'dark + Español / dark',
          child: _page(
            AppSettings(theme: ThemePreference.dark, locale: languageOf('es')),
            theme: AppTheme.dark(),
          ),
        ),
      ],
    ),
  );
}
