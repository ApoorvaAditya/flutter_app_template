import '../../domain/entities/counter.dart';

/// Presentation layer states for the counter.
/// Using sealed classes for exhaustiveness checking (Dart 3 feature).
sealed class CounterState {
  const CounterState();
}

class CounterInitial extends CounterState {
  const CounterInitial();
}

class CounterLoading extends CounterState {
  const CounterLoading();
}

class CounterLoaded extends CounterState {
  final Counter counter;

  const CounterLoaded(this.counter);
}

class CounterError extends CounterState {
  final String errorMessage;

  const CounterError(this.errorMessage);
}
