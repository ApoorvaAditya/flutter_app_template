import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/infrastructure/storage/app_storage_namespace.dart';
import 'package:template/infrastructure/storage/hive_key_value_storage_factory.dart';

class _MockHive extends Mock implements HiveInterface;

class _MockBox extends Mock implements Box<String>;

enum _TestNamespace implements StorageNamespace {
  a,
  b;

  @override
  String get storageName => name;
}

void main() {
  late _MockHive hive;

  setUp(() => hive = _MockHive());

  test('initialize prepares Hive before the factory exists', () async {
    final calls = <String>[];
    final factory = await HiveKeyValueStorageFactory.initialize(
      hive,
      initHive: () async => calls.add('init'),
    );
    expect(calls, ['init']);
    expect(factory, isA<KeyValueStorageFactory>());
  });

  test('each namespace gets its own box', () async {
    final boxA = _MockBox();
    final boxB = _MockBox();
    when(() => hive.openBox<String>('a')).thenAnswer((_) async => boxA);
    when(() => hive.openBox<String>('b')).thenAnswer((_) async => boxB);
    when(() => boxA.get('k')).thenReturn('from a');
    when(() => boxB.get('k')).thenReturn('from b');

    final factory = await HiveKeyValueStorageFactory.initialize(
      hive,
      initHive: () async {},
    );
    final storeA = await factory.open(_TestNamespace.a);
    final storeB = await factory.open(_TestNamespace.b);

    expect(await storeA.read('k'), const Some('from a'));
    expect(await storeB.read('k'), const Some('from b'));
  });

  test('app namespaces have distinct, non-empty store names', () {
    final names = AppStorageNamespace.values.map((n) => n.storageName);
    expect(names, everyElement(isNotEmpty));
    expect(names.toSet(), hasLength(AppStorageNamespace.values.length));
  });
}
