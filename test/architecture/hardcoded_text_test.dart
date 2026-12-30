// Guards AGENTS.md rule 14 ("Every visible or semantic string is an ARB
// key") by scanning every file that imports a Flutter UI library, in the app
// and in the packages: text a person reads or hears comes from
// `context.l10n` (or, in a package, from the texts the app hands it), never
// from a string literal in a widget.
//
// A literal shows up in English in every language, is missed by
// translators, and is read out as is by screen readers. The pseudo-
// localization test catches it only on the screens it renders; this scan
// catches it in every widget, before it is shown.
//
// What is flagged: a string literal with a letter in it given to `Text`,
// `SelectableText` or `TextSpan`, or to a parameter that is shown or spoken
// (`tooltip:`, `label:`, `semanticsLabel:`, `hintText:`, `message:`,
// `title:`, ...). A literal made only of interpolations and punctuation
// (`'$name, $value'`) is not: its words are localized.
//
// Self-contained on purpose (only dart:io and flutter_test), so an app built
// from this template can copy the file as is.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files that may show a literal, and why. Keyed by path suffix.
const _allowed = <String, String>{
  'error_screen.dart':
      'built where no Localizations may exist (the failure may be in them), '
      'so it carries its own short messages',
};

final _uiImport = RegExp(
  r'''^import\s+['"]package:(?:flutter/(?:widgets|material|cupertino)|'''
  '''material_ui|cupertino_ui|cupertino_native_better)[/.]''',
  multiLine: true,
);

/// Widgets whose first argument is shown.
final _textWidget = RegExp(
  r'''\b(?:Text|SelectableText|Text\.rich|TextSpan)\(\s*(['"])((?:\\.|(?!\1).)*)\1''',
);

/// Parameters whose string is shown or spoken.
final _textParam = RegExp(
  r'\b(?:tooltip|label|labelText|semanticLabel|semanticsLabel|'
  'semanticsValue|semanticsHint|hint|hintText|helperText|errorText|'
  'counterText|prefixText|suffixText|message|title|text|barrierLabel|'
  r'''placeholder)\s*:\s*(['"])((?:\\.|(?!\1).)*)\1''',
);

/// Whether a literal's [body] holds a word, once its interpolations are
/// taken out.
bool _hasWords(String body) => body
    .replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), '')
    .contains(RegExp(r'\p{L}', unicode: true));

/// [line] up to a `//` comment that is not inside a string.
String _withoutComment(String line) {
  String? quote;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
    } else if (c == "'" || c == '"') {
      quote = c;
    } else if (line.startsWith('//', i)) {
      return line.substring(0, i);
    }
  }
  return line;
}

/// Every hard-coded text in [source], as `line: text`.
List<String> _hardCoded(String source) {
  final lines = source.split('\n');
  final found = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final trimmed = line.trimLeft();
    if (trimmed.startsWith('//')) continue;
    final code = _withoutComment(line);
    final hits = [
      ..._textWidget.allMatches(code),
      ..._textParam.allMatches(code),
    ].where((m) => _hasWords(m[2]!));
    if (hits.isNotEmpty) found.add('${i + 1}: ${trimmed.trim()}');
  }
  return found;
}

List<File> _uiSources() => [
  for (final root in [
    'lib',
    ...Directory('packages').listSync().map((d) => '${d.path}/lib'),
  ])
    if (Directory(root).existsSync())
      for (final f in Directory(root).listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !RegExp(r'\.(g|freezed|config|module)\.dart$').hasMatch(f.path) &&
            !f.path.contains('/l10n/gen/') &&
            !f.path.contains('/build/') &&
            !f.path.contains('/.dart_tool/') &&
            _uiImport.hasMatch(f.readAsStringSync()))
          f,
];

void main() {
  final files = _uiSources();

  test('the scan finds the widget code (guards against a vacuous pass)', () {
    expect(files.length, greaterThan(40));
  });

  test('the scanner flags what it should, and nothing else', () {
    expect(_hardCoded("Text('Hello')"), hasLength(1));
    expect(_hardCoded('const Text("Retry")'), hasLength(1));
    expect(_hardCoded("TextSpan(text: 'Read more')"), hasLength(1));
    expect(_hardCoded("IconButton(tooltip: 'Close', ...)"), hasLength(1));
    expect(_hardCoded("Semantics(label: 'Counter value')"), hasLength(1));
    expect(_hardCoded("InputDecoration(hintText: 'Search')"), hasLength(1));
    expect(_hardCoded("Tooltip(message: 'Ñandú')"), hasLength(1));
    expect(_hardCoded('Text(context.l10n.retry)'), isEmpty);
    expect(_hardCoded(r"Text('$count')"), isEmpty);
    expect(_hardCoded(r"semanticsLabel: '$label, ${value.name}'"), isEmpty);
    expect(_hardCoded("Text('—')"), isEmpty);
    expect(_hardCoded("// Text('Hello')"), isEmpty);
    expect(_hardCoded("Text(l10n.x), // label: 'not code'"), isEmpty);
    expect(_hardCoded("const ValueKey('counter_text')"), isEmpty);
  });

  test('widgets show and speak only localized text', () {
    final offenders = [
      for (final f in files)
        if (!_allowed.keys.any(f.path.endsWith))
          for (final hit in _hardCoded(f.readAsStringSync())) '${f.path}:$hit',
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'Add the string to lib/l10n/arb/app_en.arb (and every other ARB '
          'file) and read it with context.l10n.key. A package takes its texts '
          'from the app (a `...Texts` value).\n${offenders.join('\n')}',
    );
  });
}
