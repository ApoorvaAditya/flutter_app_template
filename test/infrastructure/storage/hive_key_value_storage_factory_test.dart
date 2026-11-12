import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/infrastructure/storage/hive_key_value_storage_factory.dart';

class _MockHive extends Mock implements HiveInterface;

class _MockBox extends Mock implements Box<String>;

void main() {
  late _MockHive hive;
  late int initCalls;
  late HiveKeyValueStorageFactory factory;

  setUp(() {
    hive = _MockHive();
    initCalls = 0;
    factory = HiveKeyValueStorageFactory(
      hive,
      initHive: () async => initCalls++,
    );
  });

  test('open before initialize throws StateError', () {
    expect(() => factory.open('a'), throwsStateError);
  });

  test('initialize prepares Hive only once', () async {
    await factory.initialize();
    await factory.initialize();
    expect(initCalls, 1);
  });

  test('each namespace gets its own box', () async {
    final boxA = _MockBox();
    final boxB = _MockBox();
    when(() => hive.openBox<String>('a')).thenAnswer((_) async => boxA);
    when(() => hive.openBox<String>('b')).thenAnswer((_) async => boxB);
    when(() => boxA.get('k')).thenReturn('from a');
    when(() => boxB.get('k')).thenReturn('from b');

    await factory.initialize();
    final storeA = await factory.open('a');
    final storeB = await factory.open('b');

    expect(await storeA.read('k'), const Some('from a'));
    expect(await storeB.read('k'), const Some('from b'));
  });
}
