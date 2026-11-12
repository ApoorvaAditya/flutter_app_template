import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:template/features/counter/domain/value_objects/counter_value.dart';

part 'counter.freezed.dart';

/// A counter. Holds a [CounterValue], never a raw `int`, so it is always
/// valid.
@freezed
abstract class Counter with _$Counter {
  /// Creates a counter from already-validated parts.
  const factory Counter({required String id, required CounterValue value}) =
      _Counter;

  /// The counter used before anything has been saved.
  factory Counter.initial() =>
      const Counter(id: defaultId, value: CounterValue.zero);

  /// Identifier of the app's single counter.
  static const String defaultId = 'counter';
}
