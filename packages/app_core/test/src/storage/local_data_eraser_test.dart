import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../support/in_memory_storage.dart';

class _MockLogger extends Mock implements AppLogger;

class _Secure implements SecureStorage {
  final data = <String, String>{'token': 'x'};
  bool failing = false;

  @override
  Future<Option<String>> read(String key) async =>
      Option.fromNullable(data[key]);

  @override
  Future<void> write(String key, String value) async => data[key] = value;

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<void> clear() async {
    if (failing) throw StateError('keychain');
    data.clear();
  }
}

enum _Ns implements StorageNamespace {
  a,
  b;

  @override
  String get storageName => name;

  @override
  List<StorageMigration> get migrations => const [];
}

class _Factory implements KeyValueStorageFactory {
  final stores = {
    'a': InMemoryStorage({'k': 'v'}),
    'b': InMemoryStorage({'k': 'v'}),
  };
  String? failing;

  @override
  Future<KeyValueStorage> open(StorageNamespace namespace) async {
    if (namespace.storageName == failing) throw StateError('disk');
    return stores[namespace.storageName]!;
  }
}

class _Eraser implements LocalDataEraser {
  new(this.ok);

  final bool ok;
  int calls = 0;

  @override
  Future<Either<ErasureFailure, Unit>> erase() async {
    calls++;
    return ok ? right(unit) : left(const ErasureFailure.incomplete());
  }
}

void main() {
  group('CompositeLocalDataEraser', () {
    test('succeeds when every eraser does', () async {
      final erasers = [_Eraser(true), _Eraser(true)];
      expect(
        await CompositeLocalDataEraser(erasers).erase(),
        right<ErasureFailure, Unit>(unit),
      );
    });

    test(
      'attempts every eraser even after a failure, then reports it',
      () async {
        final erasers = [_Eraser(false), _Eraser(true), _Eraser(true)];
        expect(
          await CompositeLocalDataEraser(erasers).erase(),
          left<ErasureFailure, Unit>(const ErasureFailure.incomplete()),
        );
        expect(erasers.map((e) => e.calls), [1, 1, 1]);
      },
    );

    test('an empty composite has nothing to erase', () async {
      expect(
        await const CompositeLocalDataEraser([]).erase(),
        right<ErasureFailure, Unit>(unit),
      );
    });
  });

  group('StorageDataEraser', () {
    late _Factory factory;
    late _Secure secure;
    late _MockLogger logger;

    StorageDataEraser eraser() => StorageDataEraser(
      factory: factory,
      secure: secure,
      namespaces: _Ns.values,
      logger: logger,
    );

    setUp(() {
      factory = _Factory();
      secure = _Secure();
      logger = _MockLogger();
    });

    test('clears every listed store and the secure storage', () async {
      expect(await eraser().erase(), right<ErasureFailure, Unit>(unit));
      expect(factory.stores['a']!.data, isEmpty);
      expect(factory.stores['b']!.data, isEmpty);
      expect(secure.data, isEmpty);
    });

    test('a store that cannot be opened does not stop the rest', () async {
      factory.failing = 'a';
      expect(
        await eraser().erase(),
        left<ErasureFailure, Unit>(const ErasureFailure.incomplete()),
      );
      expect(factory.stores['a']!.data, isNotEmpty);
      expect(factory.stores['b']!.data, isEmpty);
      expect(secure.data, isEmpty);
      verify(
        () => logger.error(
          any(that: contains('the a store')),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test('a failing secure storage is reported', () async {
      secure.failing = true;
      expect(
        await eraser().erase(),
        left<ErasureFailure, Unit>(const ErasureFailure.incomplete()),
      );
      expect(factory.stores['a']!.data, isEmpty);
      verify(
        () => logger.error(
          any(that: contains('secure storage')),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });
  });
}
