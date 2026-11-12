import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/app/app.dart';
import 'package:template/di/injection.dart';
import 'package:template/features/counter/presentation/bloc/counter_bloc.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/value_objects/theme_preference.dart';
import 'package:template/features/settings/presentation/bloc/settings_bloc.dart';

import '../features/settings/helpers.dart';

class _MockCounterBloc extends MockBloc<CounterEvent, CounterState>
    implements CounterBloc;

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc;

void main() {
  late _MockSettingsBloc settingsBloc;

  setUp(() {
    final counterBloc = _MockCounterBloc();
    when(() => counterBloc.state).thenReturn(const CounterState.loading());
    settingsBloc = _MockSettingsBloc();
    getIt
      ..registerFactory<CounterBloc>(() => counterBloc)
      ..registerFactory<SettingsBloc>(() => settingsBloc);
  });

  tearDown(getIt.reset);

  testWidgets('renders nothing until settings are loaded', (tester) async {
    when(() => settingsBloc.state).thenReturn(const SettingsState.initial());
    await tester.pumpWidget(const App());
    expect(find.byType(MaterialApp), findsNothing);
    verify(() => settingsBloc.add(const SettingsEvent.started())).called(1);
  });

  testWidgets('applies the saved theme and language', (tester) async {
    when(() => settingsBloc.state).thenReturn(
      SettingsState.ready(
        AppSettings(theme: ThemePreference.dark, locale: languageOf('es')),
      ),
    );
    await tester.pumpWidget(const App());
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('es'));
    expect(find.text('Contador'), findsOneWidget);
  });
}
