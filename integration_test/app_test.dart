import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template/app/app.dart';
import 'package:template/bootstrap.dart';

/// End-to-end flow on a real device/desktop with real storage.
///
/// Run: `fvm flutter test integration_test -d macos` (or linux, windows,
/// an emulator, a simulator). Independent of the device language and of
/// values left over from earlier runs.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings apply app-wide and the counter persists changes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    // bootstrap installs app-wide error handlers; restore the test
    // framework's so failures are still reported to the test.
    final flutterOnError = FlutterError.onError;
    final platformOnError = PlatformDispatcher.instance.onError;
    await bootstrap(() => const App());
    FlutterError.onError = flutterOnError;
    PlatformDispatcher.instance.onError = platformOnError;
    // Settings and the counter load through real disk I/O, which
    // pumpAndSettle does not wait for.
    await tester.pumpUntilFound(find.byIcon(Icons.settings_outlined));

    // Switch to English via its native name (works in any device language),
    // and to dark mode.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.pageBack();
    // Waits for the route transition to finish.
    await tester.pumpAndSettle();

    // Increment whatever value an earlier run left behind.
    int currentValue() {
      final label = tester
          .getSemantics(find.bySemanticsLabel(RegExp('^Current value: ')))
          .label;
      return int.parse(label.replaceAll(RegExp('[^0-9]'), ''));
    }

    final before = currentValue();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpUntil(() => currentValue() == before + 1);
    expect(currentValue(), before + 1);

    // Leave the device as we found it: follow the system again.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    final systemOptions = find.text('System default');
    await tester.tap(systemOptions.first);
    await tester.pumpAndSettle();
    await tester.tap(systemOptions.last);
    await tester.pumpAndSettle();

    semantics.dispose();
  });
}

extension on WidgetTester {
  /// Pumps frames until [condition] holds, failing after [timeout].
  Future<void> pumpUntil(
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Condition not met within $timeout');
      }
      await pump(const Duration(milliseconds: 100));
    }
  }

  /// Pumps frames until [finder] matches at least one widget.
  Future<void> pumpUntilFound(Finder finder) =>
      pumpUntil(() => finder.evaluate().isNotEmpty);
}
