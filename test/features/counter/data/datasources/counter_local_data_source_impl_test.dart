import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/storage/key_value_storage.dart';
import 'package:template/features/counter/data/datasources/counter_local_data_source_impl.dart';
import 'package:template/features/counter/data/models/counter_model.dart';

class _MockStorage extends Mock implements KeyValueStorage {}

void main() {
  const key = 'id';

  late _MockStorage storage;
  late CounterLocalDataSourceImpl dataSource;

  setUp(() {
    storage = _MockStorage();
    dataSource = CounterLocalDataSourceImpl(storage);
  });

  test('getCounter returns None when nothing is stored', () async {
    when(() => storage.read(key)).thenAnswer((_) async => const None());
    expect(await dataSource.getCounter('id'), const None());
  });

  test('getCounter decodes stored JSON', () async {
    when(() => storage.read(key))
        .thenAnswer((_) async => const Some('{"id":"id","value":3}'));
    expect(
      await dataSource.getCounter('id'),
      const Some(CounterModel(id: 'id', value: 3)),
    );
  });

  test('getCounter throws FormatException on invalid JSON', () {
    when(() => storage.read(key))
        .thenAnswer((_) async => const Some('not json'));
    expect(() => dataSource.getCounter('id'), throwsFormatException);
  });

  test('saveCounter writes JSON under the counter id', () async {
    when(() => storage.write(any(), any())).thenAnswer((_) async {});
    await dataSource.saveCounter(const CounterModel(id: 'id', value: 9));
    verify(() => storage.write(key, '{"id":"id","value":9}')).called(1);
  });
}
