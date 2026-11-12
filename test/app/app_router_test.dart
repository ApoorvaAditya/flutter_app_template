import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/app/app_router.dart';
import 'package:template/app/not_found_page.dart';
import 'package:template/di/injection.dart';
import 'package:template/features/counter/presentation/bloc/counter_bloc.dart';
import 'package:template/features/counter/presentation/pages/counter_view.dart';
import 'package:template/features/counter/presentation/routes/counter_route.dart';
import 'package:template/l10n/l10n.dart';
import 'package:template/theme/app_theme.dart';

class _MockCounterBloc extends MockBloc<CounterEvent, CounterState>
    implements CounterBloc {}

void main() {
  setUp(() {
    final bloc = _MockCounterBloc();
    when(() => bloc.state).thenReturn(const CounterState.loading());
    getIt.registerFactory<CounterBloc>(() => bloc);
  });

  tearDown(getIt.reset);

  Future<void> pumpRouter(WidgetTester tester, {String? initialLocation}) =>
      tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createAppRouter(initialLocation: initialLocation),
        ),
      );

  test('CounterRoute resolves to the root path', () {
    expect(const CounterRoute().location, '/');
  });

  testWidgets('starts on the counter screen', (tester) async {
    await pumpRouter(tester);
    expect(find.byType(CounterView), findsOneWidget);
  });

  testWidgets('unknown locations show NotFoundPage and can go home', (
    tester,
  ) async {
    await pumpRouter(tester, initialLocation: '/does-not-exist');
    expect(find.byType(NotFoundPage), findsOneWidget);

    await tester.tap(find.text('Go to home'));
    // Not pumpAndSettle: the loading spinner animates forever.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CounterView), findsOneWidget);
  });
}
