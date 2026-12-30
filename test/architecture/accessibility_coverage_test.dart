// Guards AGENTS.md rule 13 ("Every screen's widget tests run the tap-target,
// labeled-tap-target and text-contrast guidelines") by checking that each
// screen is named in a test that calls `expectAccessible`
// (test/helpers/accessibility.dart).
//
// A screen is a public widget in `lib/features/*/presentation/pages/` or
// `.../widgets/`, or one of the app's own screens in `lib/app/` (a file
// named `*_page.dart`, `*_app.dart` or `*_screen.dart`). A `XPage` that
// only provides the bloc for its `XView` is covered by the view's tests.
//
// Self-contained on purpose (only dart:io and flutter_test), so an app built
// from this template can copy the file (with the helper) as is.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screens that need no accessibility test, and why.
const _allowed = <String, String>{};

/// The files that hold screens.
List<File> _screenFiles() => [
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File &&
        f.path.endsWith('.dart') &&
        !RegExp(r'\.(g|freezed)\.dart$').hasMatch(f.path) &&
        (RegExp('/features/[^/]+/presentation/(pages|widgets)/')
                .hasMatch(f.path) ||
            RegExp(r'^lib/app/\w+_(page|app|screen)\.dart$').hasMatch(f.path)))
      f,
];

/// The public widgets and widget builders that [source] declares.
List<String> _screens(String source) => [
  for (final m in RegExp(
    r'^(?:final |base )?class ([A-Z]\w*) extends \w*Widget\b',
    multiLine: true,
  ).allMatches(source))
    m[1]!,
  for (final m in RegExp(
    r'^Widget (build[A-Z]\w*)\(',
    multiLine: true,
  ).allMatches(source))
    m[1]!,
];

void main() {
  final files = _screenFiles();
  final accessible = [
    for (final f in Directory('test').listSync(recursive: true))
      if (f is File && f.path.endsWith('_test.dart'))
        if (f.readAsStringSync() case final text
            when text.contains('expectAccessible('))
          text,
  ];

  test('the scan finds the screens (guards against a vacuous pass)', () {
    expect(files.length, greaterThan(5));
    expect(accessible, isNotEmpty);
  });

  test('every screen is checked against the accessibility guidelines', () {
    final names = {for (final f in files) ..._screens(f.readAsStringSync())};
    final missing = [
      for (final name in names)
        if (!_allowed.containsKey(name) &&
            // A page that only provides the bloc of its view.
            !(name.endsWith('Page') &&
                names.contains('${name.substring(0, name.length - 4)}View')) &&
            !accessible.any((text) => RegExp('\\b$name\\b').hasMatch(text)))
          name,
    ];
    expect(
      missing,
      isEmpty,
      reason:
          'Pump the screen in a test, in the light and the dark theme, and '
          'call `await expectAccessible(tester)` '
          '(test/helpers/accessibility.dart).\n${missing.join('\n')}',
    );
  });
}
