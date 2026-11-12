import 'package:flutter_test/flutter_test.dart';
import 'package:template/features/counter/domain/entities/counter.dart';
import 'package:template/features/counter/domain/value_objects/counter_value.dart';

/// A valid [CounterValue]; fails the test if [value] is out of range.
CounterValue counterValueOf(int value) =>
    CounterValue.create(value).getOrElse((failure) => fail('$failure'));

/// The default counter holding [value].
Counter counterOf(int value) =>
    Counter(id: Counter.defaultId, value: counterValueOf(value));
