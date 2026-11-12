import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/infrastructure/storage/hive_key_value_storage.dart';

class _MockBox extends Mock implements Box<String>;

void main() {
  late _MockBox box;
  late HiveKeyValueStorage storage;

  setUp(() {
    box = _MockBox();
    storage = HiveKeyValueStorage(box);
  });

  test('read returns None when the key is absent', () async {
    when(() => box.get('k')).thenReturn(null);
    expect(await storage.read('k'), const None());
  });

  test('read returns the stored value', () async {
    when(() => box.get('k')).thenReturn('v');
    expect(await storage.read('k'), const Some('v'));
  });

  test('write puts the value', () async {
    when(() => box.put(any<dynamic>(), any())).thenAnswer((_) async {});
    await storage.write('k', 'v');
    verify(() => box.put('k', 'v')).called(1);
  });

  test('delete removes the key', () async {
    when(() => box.delete(any<dynamic>())).thenAnswer((_) async {});
    await storage.delete('k');
    verify(() => box.delete('k')).called(1);
  });

  test('clear empties the box', () async {
    when(() => box.clear()).thenAnswer((_) async => 3);
    await storage.clear();
    verify(() => box.clear()).called(1);
  });
}
