// Guards AGENTS.md "Layers" by scanning the imports of every feature: the
// dependencies point inward (presentation → application → domain ← data),
// so the domain stays pure Dart and testable alone, and no screen reaches
// past its use cases into storage or the network.
//
// | Layer        | May import                                              |
// |--------------|---------------------------------------------------------|
// | domain       | dart: (not io, ui), app_core, fpdart, freezed_annotation,|
// |              | fast_immutable_collections, meta, any feature's domain  |
// | application  | the same, injectable, any feature's application         |
// | data         | anything but presentation and the app's UI folders      |
// | presentation | anything but data and infrastructure                    |
//
// The feature brick (`bricks/feature`) is scanned too, so a generated
// feature starts out right. Self-contained on purpose (only dart:io and
// flutter_test); the package name comes from pubspec.yaml, so an app built
// from this template can copy the file as is.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Imports a file may have that its layer would refuse, and why. Keyed by
/// `path suffix → import`.
const _allowed = <String, String>{};

const _layers = ['domain', 'application', 'data', 'presentation'];

/// Packages the domain may use: pure Dart with no I/O.
const _domainPackages = {
  'app_core',
  'fpdart',
  'freezed_annotation',
  'fast_immutable_collections',
  'meta',
};

/// The package name of the app (`template` until it is renamed).
String _appPackage() => RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())![1]!;

/// What one import is, as seen from a feature: `('layer', 'domain')`,
/// `('app', 'design_system')`, `('package', 'dio')` or `('dart', 'io')`.
(String, String) _kind(String uri, String app) {
  final feature = RegExp('^package:$app/features/[^/]+/(${_layers.join('|')})/')
      .firstMatch(uri);
  if (feature != null) return ('layer', feature[1]!);
  final local = RegExp('^package:$app/([^/]+)/').firstMatch(uri);
  if (local != null) return ('app', local[1]!);
  if (uri.startsWith('dart:')) return ('dart', uri.substring(5));
  final package = RegExp('^package:([^/]+)/').firstMatch(uri);
  if (package != null) return ('package', package[1]!);
  return ('relative', uri);
}

/// Why [layer] may not import [uri], or `null` when it may.
String? _refusal(String layer, String uri, String app) {
  final (kind, name) = _kind(uri, app);
  final pureDart = switch ((kind, name)) {
    ('dart', 'io' || 'ui' || 'html' || 'js_interop') => false,
    ('dart', _) => true,
    ('package', final p) => _domainPackages.contains(p),
    ('layer', 'domain') => true,
    _ => false,
  };
  return switch (layer) {
    'domain' when !pureDart =>
      'the domain is pure Dart: entities, value objects, failures and '
          'repository interfaces only',
    'application'
        when !pureDart &&
            !(kind == 'package' && name == 'injectable') &&
            !(kind == 'layer' && name == 'application') =>
      'use cases depend on the domain only (and injectable)',
    'data'
        when kind == 'layer' && name == 'presentation' ||
            kind == 'app' &&
                const {'app', 'design_system', 'theme'}.contains(name) ||
            kind == 'package' &&
                const {
                  'flutter',
                  'material_ui',
                  'cupertino_ui',
                }.contains(name) =>
      'data never knows about screens',
    'presentation'
        when kind == 'layer' && name == 'data' ||
            kind == 'app' && name == 'infrastructure' =>
      'screens reach storage and the network through use cases',
    _ => null,
  };
}

/// Every refused import in the feature file at [path] with [source], as
/// `path: import (why)`.
List<String> _offenders(String path, String source, String app) {
  final layer = RegExp('/features/[^/]+/(${_layers.join('|')})/')
      .firstMatch(path)?[1];
  if (layer == null) return const [];
  return [
    for (final m in RegExp(
      r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    ).allMatches(source))
      if (_refusal(layer, m[1]!, app) case final why?
          when _allowed['$path → ${m[1]}'] == null)
        '$path: ${m[1]} ($why)',
  ];
}

void main() {
  final app = _appPackage();
  final files = [
    for (final root in ['lib/features', 'bricks/feature/__brick__/lib'])
      if (Directory(root).existsSync())
        for (final f in Directory(root).listSync(recursive: true))
          if (f is File &&
              f.path.endsWith('.dart') &&
              !RegExp(r'\.(g|freezed|config|module)\.dart$').hasMatch(f.path))
            f,
  ];

  test('the scan finds the features (guards against a vacuous pass)', () {
    expect(files.length, greaterThan(50));
  });

  test('the rules refuse what they should, and nothing else', () {
    String? why(String layer, String uri) => _refusal(layer, uri, 'template');
    expect(why('domain', 'package:flutter/widgets.dart'), isNotNull);
    expect(why('domain', 'package:dio/dio.dart'), isNotNull);
    expect(why('domain', 'dart:io'), isNotNull);
    expect(why('domain', 'package:template/features/a/data/x.dart'), isNotNull);
    expect(why('domain', 'package:template/di/injection.dart'), isNotNull);
    expect(why('domain', 'package:fpdart/fpdart.dart'), isNull);
    expect(why('domain', 'dart:math'), isNull);
    expect(why('domain', 'package:template/features/b/domain/y.dart'), isNull);
    expect(why('application', 'package:injectable/injectable.dart'), isNull);
    expect(
      why('application', 'package:template/features/a/data/x.dart'),
      isNotNull,
    );
    expect(why('application', 'package:hive_ce/hive_ce.dart'), isNotNull);
    expect(
      why('data', 'package:template/features/a/presentation/x.dart'),
      isNotNull,
    );
    expect(why('data', 'package:material_ui/material_ui.dart'), isNotNull);
    expect(why('data', 'package:dio/dio.dart'), isNull);
    expect(
      why('presentation', 'package:template/features/a/data/x.dart'),
      isNotNull,
    );
    expect(
      why('presentation', 'package:template/infrastructure/x.dart'),
      isNotNull,
    );
    expect(
      why('presentation', 'package:template/features/a/application/x.dart'),
      isNull,
    );
    expect(why('presentation', 'package:template/di/injection.dart'), isNull);
  });

  test('each layer imports only what it may', () {
    final offenders = [
      for (final f in files)
        ..._offenders(
          f.path,
          // The brick's own package and folder names are placeholders.
          f
              .readAsStringSync()
              .replaceAll('{{package}}', app)
              .replaceAll(RegExp(r'\{\{name\.snakeCase\(\)\}\}'), 'brick'),
          app,
        ),
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'Dependencies point inward: presentation → application → domain '
          '← data (AGENTS.md "Layers").\n${offenders.join('\n')}',
    );
  });
}
