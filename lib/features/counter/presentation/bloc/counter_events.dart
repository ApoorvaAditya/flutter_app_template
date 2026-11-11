/// Presentation layer events for the counter.
/// Using sealed classes for exhaustiveness checking (Dart 3 feature).
sealed class CounterEvent {
  const CounterEvent();
}

class IncrementPressed extends CounterEvent {
  const IncrementPressed();
}

class DecrementPressed extends CounterEvent {
  const DecrementPressed();
}

class CounterInitialized extends CounterEvent {
  const CounterInitialized();
}
