import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/features/counter/data/datasources/counter_local_data_source_impl.dart';
import 'package:template/features/counter/data/models/counter_model.dart';

class _MockHive extends Mock implements HiveInterface {}

class _MockBox extends Mock implements Box<String> {}

void main() {
  late _MockHive hive;
  late _MockBox box;
  late HiveCounterLocalDataSource dataSource;

  setUp(() {
    hive = _MockHive();
    box = _MockBox();
    when(() => hive.openBox<String>(any())).thenAnswer((_) async => box);
    when(() => box.isOpen).thenReturn(true);
    dataSource = HiveCounterLocalDataSource(hive);
  });

  test('throws StateError when used before initialize', () {
    expect(() => dataSource.getCounter('id'), throwsStateError);
  });

  test('initialize opens the box only once', () async {
    await dataSource.initialize();
    await dataSource.initialize();
    verify(() => hive.openBox<String>(any())).called(1);
  });

  group('after initialize', () {
    setUp(() => dataSource.initialize());

    test('getCounter returns None when nothing is stored', () async {
      when(() => box.get('id')).thenReturn(null);
      expect(await dataSource.getCounter('id'), const None());
    });

    test('getCounter decodes stored JSON', () async {
      when(() => box.get('id')).thenReturn('{"id":"id","value":3}');
      expect(
        await dataSource.getCounter('id'),
        const Some(CounterModel(id: 'id', value: 3)),
      );
    });

    test('getCounter throws FormatException on invalid JSON', () {
      when(() => box.get('id')).thenReturn('not json');
      expect(() => dataSource.getCounter('id'), throwsFormatException);
    });

    test('saveCounter writes JSON under the model id', () async {
      when(() => box.put(any<dynamic>(), any())).thenAnswer((_) async {});
      await dataSource.saveCounter(const CounterModel(id: 'id', value: 9));
      verify(() => box.put('id', '{"id":"id","value":9}')).called(1);
    });
  });
}
