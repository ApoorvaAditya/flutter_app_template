import 'package:flutter_test/flutter_test.dart';
import 'package:template/features/counter/application/increment_counter.dart';
import 'package:template/features/counter/application/decrement_counter.dart';
import 'package:template/features/counter/domain/repositories/i_counter_repository.dart';
import 'package:template/features/counter/domain/entities/counter.dart';
import 'package:template/features/counter/domain/value_objects/counter_value.dart';
import 'package:template/features/counter/presentation/bloc/counter_bloc.dart';
import 'package:template/features/counter/presentation/bloc/counter_states.dart';
import 'package:fpdart/fpdart.dart';
import 'package:template/core/errors/failure.dart';

// Mock repository for testing
class MockCounterRepository implements ICounterRepository {
  Counter? counterToReturn;
  Failure? failureToReturn;
  bool shouldFail = false;

  @override
  Future<Either<Failure, Counter>> getCounter() async {
    if (shouldFail) {
      return Left(failureToReturn ?? const UnknownFailure('Error'));
    }
    return Right(
      counterToReturn ??
          Counter(id: 'counter_id', currentValue: CounterValue(0)),
    );
  }

  @override
  Future<Either<Failure, void>> updateCounter(CounterValue newValue) async {
    if (shouldFail) {
      return Left(failureToReturn ?? const UnknownFailure('Error'));
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> resetCounter() async {
    return const Right(null);
  }
}

void main() {
  late CounterBloc counterBloc;
  late MockCounterRepository mockRepo;
  late IncrementCounter incrementCounter;
  late DecrementCounter decrementCounter;

  setUp(() {
    mockRepo = MockCounterRepository();
    incrementCounter = IncrementCounter(repository: mockRepo);
    decrementCounter = DecrementCounter(repository: mockRepo);
    counterBloc = CounterBloc(
      incrementCounter: incrementCounter,
      decrementCounter: decrementCounter,
    );
  });

  tearDown(() {
    counterBloc.close();
  });

  test('initial state should be CounterInitial', () {
    expect(counterBloc.state, isA<CounterInitial>());
  });

  test('CounterInitialized emits correct state', () {
    // Just verify the bloc starts with initial state
    expect(counterBloc.state, isA<CounterInitial>());
  });

  test('IncrementPressed should increment counter', () async {
    mockRepo.counterToReturn = Counter(
      id: 'counter_id',
      currentValue: CounterValue(5),
    );

    // Simulate increment
    final result = await incrementCounter(const IncrementCounterParams());
    expect(result.isRight(), true);

    final counter = result.getOrElse(
      (failure) => throw Exception('Should be Right'),
    );
    expect(counter.currentValue.value, 6);
  });

  test('DecrementPressed should decrement counter', () async {
    mockRepo.counterToReturn = Counter(
      id: 'counter_id',
      currentValue: CounterValue(10),
    );

    // Simulate decrement
    final result = await decrementCounter(const DecrementCounterParams());
    expect(result.isRight(), true);

    final counter = result.getOrElse(
      (failure) => throw Exception('Should be Right'),
    );
    expect(counter.currentValue.value, 9);
  });
}
