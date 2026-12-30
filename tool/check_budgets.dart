// Fails when the app grows past its size or startup budget
// (tool/budgets.json). ADR 0025.
//
// Usage:
//   fvm flutter build web --release --dart-define-from-file=config/production.json
//   fvm dart run tool/check_budgets.dart size
//
//   fvm flutter run --profile --trace-startup -d linux \
//     --dart-define-from-file=config/production.json   (a few times, keeping
//     each build/start_up_info.json)
//   fvm dart run tool/check_budgets.dart startup <start_up_info.json>...
//
// - size: the gzipped main.dart.js (what a browser downloads first) and the
//   assets folder of build/web.
// - startup: the median time to the first rasterized frame of a profile
//   build, over the runs given (one run on a shared CI machine is noisy).
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final budgets = switch (jsonDecode(
    File('tool/budgets.json').readAsStringSync(),
  )) {
    final Map<String, Object?> map => map,
    _ => const <String, Object?>{},
  };
  final failures = switch (args) {
    ['size'] => _size(_section(budgets, 'web')),
    ['startup', ...final files] when files.isNotEmpty => _startup(
      _section(budgets, 'startup'),
      files,
    ),
    _ => _usage(),
  };
  if (failures.isNotEmpty) {
    stderr
      ..writeln(failures.join('\n'))
      ..writeln('check_budgets: FAILED');
    exit(1);
  }
  stdout.writeln('check_budgets: within budget');
}

List<String> _usage() {
  stderr.writeln(
    'Usage: dart run tool/check_budgets.dart size\n'
    '       dart run tool/check_budgets.dart startup <start_up_info.json>...',
  );
  exit(64);
}

Map<String, Object?> _section(Map<String, Object?> budgets, String name) =>
    switch (budgets[name]) {
      final Map<String, Object?> section => section,
      _ => const {},
    };

num _budget(Map<String, Object?> section, String key) => switch (section[key]) {
  final num value => value,
  _ => throw StateError('tool/budgets.json has no number for $key'),
};

List<String> _size(Map<String, Object?> budget) {
  final js = File('build/web/main.dart.js');
  final assets = Directory('build/web/assets');
  if (!js.existsSync() || !assets.existsSync()) {
    return ['build/web is missing: run `flutter build web --release` first'];
  }
  final gzipped = gzip.encode(js.readAsBytesSync()).length;
  final assetBytes = assets
      .listSync(recursive: true)
      .whereType<File>()
      .fold<int>(0, (sum, f) => sum + f.lengthSync());
  return [
    ..._check(
      'main.dart.js, gzipped',
      gzipped,
      _budget(budget, 'mainDartJsGzipBytes'),
      'bytes',
    ),
    ..._check(
      'build/web/assets',
      assetBytes,
      _budget(budget, 'assetsBytes'),
      'bytes',
    ),
  ];
}

List<String> _startup(Map<String, Object?> budget, List<String> files) {
  final times = <double>[];
  for (final path in files) {
    final micros = switch (jsonDecode(File(path).readAsStringSync())) {
      {'timeToFirstFrameRasterizedMicros': final num value} => value,
      _ => throw StateError('$path has no timeToFirstFrameRasterizedMicros'),
    };
    times.add(micros / 1000);
  }
  times.sort();
  final median = times[times.length ~/ 2];
  stdout.writeln(
    'first frame rasterized (ms): ${times.map((t) => t.round()).join(', ')}',
  );
  return _check(
    'median time to the first frame',
    median.round(),
    _budget(budget, 'linuxFirstFrameRasterizedMs'),
    'ms',
  );
}

List<String> _check(String what, int value, num budget, String unit) {
  final share = (value / budget * 100).round();
  stdout.writeln('$what: $value $unit of $budget ($share%)');
  return value > budget
      ? ['$what is $value $unit, over its budget of $budget $unit']
      : const [];
}
