// Fails when a function grows past the size limits in analysis/strict.yaml,
// or when code or a file in the app or a package is no longer used.
//
// Usage: fvm dart run tool/check_code_metrics.dart
//
// Runs dart_code_linter (the maintained, free fork of dart_code_metrics):
// - `metrics analyze` on lib/ and every packages/*/lib: cyclomatic
//   complexity, nesting and length of each function (limits in
//   analysis/strict.yaml);
// - `check-unused-files` and `check-unused-code` on lib/ and on each
//   package, so dead code is removed instead of maintained.
//
// The app's design system (lib/design_system) is a toolkit for the screens
// an app adds: the template's own screens use only part of it, so it is
// left out of the unused checks. Its widgets are covered by their tests.
// ADR 0023.
import 'dart:io';

const _generated =
    '{/**.g.dart,/**.freezed.dart,/**.config.dart,'
    '/**.module.dart,/**/l10n/gen/**}';

Future<void> main() async {
  final dart = Platform.resolvedExecutable;
  final packages =
      Directory('packages').listSync().whereType<Directory>().toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  var failed = false;

  Future<void> run(String title, List<String> args, [String dir = '.']) async {
    stdout.writeln('\n== $title');
    final process = await Process.start(
      dart,
      ['run', 'dart_code_linter:metrics', ...args],
      workingDirectory: dir,
      mode: ProcessStartMode.inheritStdio,
    );
    if (await process.exitCode != 0) failed = true;
  }

  await run('function size limits', [
    'analyze',
    'lib',
    for (final p in packages) '${p.path}/lib',
    '--exclude=$_generated',
    '--set-exit-on-violation-level=warning',
    '--no-congratulate',
  ]);
  const appUnused =
      '{/**.g.dart,/**.freezed.dart,/**.config.dart,'
      '/**.module.dart,/**/l10n/gen/**,lib/design_system/**}';
  await run('unused files (app)', [
    'check-unused-files',
    'lib',
    '--exclude=$appUnused',
  ]);
  await run('unused code (app)', [
    'check-unused-code',
    'lib',
    '--exclude=$appUnused',
  ]);
  for (final p in packages) {
    final name = p.path.split('/').last;
    await run('unused files ($name)', [
      'check-unused-files',
      'lib',
      '--exclude=$_generated',
    ], p.path);
    await run('unused code ($name)', [
      'check-unused-code',
      'lib',
      '--exclude=$_generated',
    ], p.path);
  }

  if (failed) {
    stderr.writeln('\ncheck_code_metrics: FAILED');
    exit(1);
  }
  stdout.writeln('\ncheck_code_metrics: within the limits, nothing unused');
}
