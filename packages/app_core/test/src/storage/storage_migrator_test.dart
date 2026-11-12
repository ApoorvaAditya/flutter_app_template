import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:test/test.dart';

import '../../support/in_memory_storage.dart';

final class _Namespace implements StorageNamespace {
  const new(this.migrations);

  @override
  String get storageName => 'test';

  @override
  final List<StorageMigration> migrations;
}

void main() {
  /// A migration that appends [tag] to the `log` entry.
  StorageMigration step(String tag) => (storage) async {
    final log = (await storage.read('log')).getOrElse(() => '');
    await storage.write('log', '$log$tag');
  };

  Future<String?> marker(InMemoryStorage s) async =>
      s.data[storageSchemaVersionKey];

  test('schemaVersion is derived from the migrations', () {
    expect(const _Namespace([]).schemaVersion, 1);
    expect(_Namespace([step('a'), step('b')]).schemaVersion, 3);
  });

  test('a fresh store at version 1 just gets the marker', () async {
    final storage = InMemoryStorage();
    await migrateStorage(const _Namespace([]), storage);
    expect(await marker(storage), '1');
  });

  test(
    'an unmarked store is version 1: every migration runs, in order',
    () async {
      final storage = InMemoryStorage({'legacy': 'data'});
      await migrateStorage(_Namespace([step('a'), step('b')]), storage);
      expect(storage.data['log'], 'ab');
      expect(storage.data['legacy'], 'data');
      expect(await marker(storage), '3');
    },
  );

  test('only the pending migrations run', () async {
    final storage = InMemoryStorage({storageSchemaVersionKey: '2'});
    await migrateStorage(_Namespace([step('a'), step('b')]), storage);
    expect(storage.data['log'], 'b');
    expect(await marker(storage), '3');
  });

  test('an up-to-date store is left untouched', () async {
    final storage = InMemoryStorage({storageSchemaVersionKey: '3'});
    await migrateStorage(_Namespace([step('a'), step('b')]), storage);
    expect(storage.data, {storageSchemaVersionKey: '3'});
  });

  test(
    'a failing migration propagates and leaves the store retryable',
    () async {
      final storage = InMemoryStorage();
      final failing = _Namespace([
        step('a'),
        (_) async => throw StateError('boom'),
        step('c'),
      ]);
      await expectLater(migrateStorage(failing, storage), throwsStateError);
      expect(storage.data['log'], 'a');
      expect(
        await marker(storage),
        isNull,
        reason: 'marker only after success',
      );
    },
  );

  test('a store from a newer app is refused', () async {
    final storage = InMemoryStorage({storageSchemaVersionKey: '9'});
    await expectLater(
      migrateStorage(_Namespace([step('a')]), storage),
      throwsA(
        isA<UnsupportedStorageVersion>()
            .having((e) => e.found, 'found', 9)
            .having((e) => e.known, 'known', 2),
      ),
    );
    expect(storage.data, {storageSchemaVersionKey: '9'});
  });

  test('an unreadable marker is refused', () async {
    for (final raw in ['abc', '0', '-2', '']) {
      final storage = InMemoryStorage({storageSchemaVersionKey: raw});
      await expectLater(
        migrateStorage(const _Namespace([]), storage),
        throwsA(isA<InvalidStorageVersion>()),
        reason: 'marker "$raw"',
      );
    }
  });

  test('exceptions describe themselves', () {
    expect(
      const UnsupportedStorageVersion(found: 3, known: 2).toString(),
      contains('3'),
    );
    expect(const InvalidStorageVersion('x').toString(), contains('x'));
  });
}
