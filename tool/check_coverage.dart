// Fails when line coverage of hand-written code is below a threshold.
//
// Usage: dart run tool/check_coverage.dart <lcov.info> <minimum-percent>
// Generated code (*.g.dart, *.freezed.dart, *.config.dart, lib/l10n/gen/)
// is excluded.
import 'dart:io';

final RegExp _generated = RegExp(
  r'(\.g\.dart|\.freezed\.dart|\.config\.dart)$|/l10n/gen/',
);

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/check_coverage.dart <lcov.info> <minimum>',
    );
    exit(64);
  }
  final file = File(args[0]);
  final minimum = double.tryParse(args[1]);
  if (!file.existsSync() || minimum == null) {
    stderr.writeln('Missing ${args[0]} or invalid minimum ${args[1]}');
    exit(64);
  }

  final uncovered = <String, int>{};
  var hit = 0;
  var total = 0;
  String? current;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3);
      current = _generated.hasMatch(path) ? null : path;
    } else if (line.startsWith('DA:') && current != null) {
      total++;
      if (int.parse(line.split(',')[1]) > 0) {
        hit++;
      } else {
        uncovered.update(current, (n) => n + 1, ifAbsent: () => 1);
      }
    }
  }

  final percent = total == 0 ? 100.0 : hit * 100 / total;
  stdout.writeln(
    'Coverage: ${percent.toStringAsFixed(1)}% ($hit/$total lines), '
    'minimum ${minimum.toStringAsFixed(1)}%',
  );
  if (percent < minimum) {
    stdout.writeln('Uncovered lines per file:');
    final sorted = uncovered.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final MapEntry(:key, :value) in sorted) {
      stdout.writeln('  $value\t$key');
    }
    exit(1);
  }
}
