import 'package:equatable/equatable.dart';
import '../value_objects/counter_value.dart';

/// Domain entity representing a counter.
/// Contains an ID and a CounterValue (always valid).
class Counter extends Equatable {
  final String id;
  final CounterValue currentValue;

  const Counter({
    required this.id,
    required this.currentValue,
  });

  Counter copyWith({String? id, CounterValue? currentValue}) {
    return Counter(
      id: id ?? this.id,
      currentValue: currentValue ?? this.currentValue,
    );
  }

  @override
  List<Object?> get props => [id, currentValue];

  @override
  String toString() => 'Counter(id: $id, currentValue: $currentValue)';
}
