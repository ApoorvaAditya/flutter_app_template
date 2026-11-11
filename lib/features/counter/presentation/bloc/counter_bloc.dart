import 'package:flutter_bloc/flutter_bloc.dart';
import '../../application/increment_counter.dart';
import '../../application/decrement_counter.dart';
import '../../domain/entities/counter.dart';
import '../../domain/value_objects/counter_value.dart';
import 'counter_events.dart';
import 'counter_states.dart';

/// BLoC that handles counter business logic.
/// Maps UI events to use case calls and emits appropriate states.
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  final IncrementCounter incrementCounter;
  final DecrementCounter decrementCounter;

  CounterBloc({required this.incrementCounter, required this.decrementCounter})
    : super(const CounterInitial()) {
    on<CounterInitialized>(_onInitialized);
    on<IncrementPressed>(_onIncrementPressed);
    on<DecrementPressed>(_onDecrementPressed);
  }

  Future<void> _onInitialized(
    CounterInitialized event,
    Emitter<CounterState> emit,
  ) async {
    emit(const CounterLoading());

    try {
      // Initialize counter from repository (will be handled by use case)
      emit(
        CounterLoaded(Counter(id: 'counter_id', currentValue: CounterValue(0))),
      );
    } catch (e) {
      emit(CounterError('Failed to initialize counter: $e'));
    }
  }

  Future<void> _onIncrementPressed(
    IncrementPressed event,
    Emitter<CounterState> emit,
  ) async {
    switch (state) {
      case CounterLoaded():
        try {
          final result = await incrementCounter(const IncrementCounterParams());

          result.fold(
            (failure) => emit(CounterError(failure.toString())),
            (counter) => emit(CounterLoaded(counter)),
          );
        } catch (e) {
          emit(CounterError('Failed to increment: $e'));
        }
        break;
      default:
        emit(CounterError('Failed to increment'));
    }
  }

  Future<void> _onDecrementPressed(
    DecrementPressed event,
    Emitter<CounterState> emit,
  ) async {
    switch (state) {
      case CounterLoaded():
        try {
          final result = await decrementCounter(const DecrementCounterParams());

          result.fold(
            (failure) => emit(CounterError(failure.toString())),
            (counter) => emit(CounterLoaded(counter)),
          );
        } catch (e) {
          emit(CounterError('Failed to decrement: $e'));
        }
        break;
      default:
        emit(CounterError('Failed to decrement'));
    }
  }
}
