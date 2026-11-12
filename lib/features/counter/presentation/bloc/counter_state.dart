part of 'counter_bloc.dart';

/// Every state the counter screen can be in. Sealed, so UI `switch`es are
/// exhaustive and no state can go unhandled.
@freezed
sealed class CounterState with _$CounterState {
  /// Nothing requested yet.
  const factory CounterState.initial() = CounterInitial;

  /// The counter is being loaded.
  const factory CounterState.loading() = CounterLoading;

  /// A valid [counter] is available.
  const factory CounterState.loaded(Counter counter) = CounterLoaded;

  /// The last operation failed with [failure]. Dispatch
  /// [CounterEvent.started] to recover.
  const factory CounterState.error(CounterFailure failure) = CounterError;
}
