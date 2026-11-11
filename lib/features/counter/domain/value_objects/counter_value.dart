import '../../../../core/errors/failure.dart';

/// Value object that represents a counter value.
/// Always valid by construction - throws if invalid.
class CounterValue {
  final int value;

  const CounterValue._(this.value);

  /// Factory that validates at construction time.
  /// Throws ValueFailure if the value is invalid.
  factory CounterValue(int input) {
    if (input < 0) {
      throw const CounterValueFailure.invalid('Counter cannot be negative');
    }
    if (input > 2147483647) {
      throw const CounterValueFailure.invalid('Counter exceeds maximum value');
    }
    return CounterValue._(input);
  }

  CounterValue increment() => CounterValue(value + 1);
  CounterValue decrement() => CounterValue(value - 1);

  @override
  String toString() => 'CounterValue($value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CounterValue &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

/// Failure type for counter value validation errors
class CounterValueFailure extends Failure {
  final String reason;

  const CounterValueFailure.invalid(this.reason)
    : super(message: 'Invalid counter value: $reason');

  @override
  String toString() => 'CounterValueFailure: $reason';
}
