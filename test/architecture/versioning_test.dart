// Guards ADR 0026: the version in pubspec.yaml is Semantic Versioning with a
// build number, and release-please's manifest names the same version, so
// the next release pull request starts from the right one.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final version = RegExp(
    r'^version:\s*(\S+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec)?[1];

  test('pubspec.yaml has a semantic version and a build number', () {
    expect(version, matches(RegExp(r'^\d+\.\d+\.\d+\+\d+$')));
  });

  test('release-please starts from the version in pubspec.yaml', () {
    final manifest = switch (jsonDecode(
      File('.release-please-manifest.json').readAsStringSync(),
    )) {
      {'.': final String v} => v,
      _ => null,
    };
    expect(manifest, isNotNull, reason: 'the manifest names the app as "."');
    expect(version?.split('+').first, manifest);
  });

  test('release-please writes a Dart release with v-prefixed tags', () {
    final config = File('release-please-config.json').readAsStringSync();
    expect(config, contains('"release-type": "dart"'));
    expect(config, contains('"include-v-in-tag": true'));
  });
}
