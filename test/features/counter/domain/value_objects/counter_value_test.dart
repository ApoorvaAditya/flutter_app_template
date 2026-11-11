import 'package:flutter_test/flutter_test.dart';
import 'package:template/features/counter/domain/value_objects/counter_value.dart';

void main() {
  group('CounterValue', () {
    test('valid counter value should be created successfully', () {
      final value = CounterValue(42);
      expect(value.value, 42);
    });

    test('zero should be valid', () {
      final value = CounterValue(0);
      expect(value.value, 0);
    });

    test('negative value should throw', () {
      expect(() => CounterValue(-1), throwsA(isA<CounterValueFailure>()));
    });

    test('value exceeding max int should throw', () {
      expect(() => CounterValue(2147483648), throwsA(isA<CounterValueFailure>()));
    });

    test('increment should create new valid counter', () {
      final value = CounterValue(42);
      final incremented = value.increment();
      expect(incremented.value, 43);
    });

    test('decrement should create new valid counter', () {
      final value = CounterValue(42);
      final decremented = value.decrement();
      expect(decremented.value, 41);
    });

    test('equatable equality should work', () {
      final value1 = CounterValue(42);
      final value2 = CounterValue(42);
      expect(value1, value2);
    });
  });
}
