import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:template/core/errors/failure.dart';
import 'package:template/features/counter/application/decrement_counter.dart';
import 'package:template/features/counter/domain/entities/counter.dart';
import 'package:template/features/counter/domain/repositories/i_counter_repository.dart';
import 'package:template/features/counter/domain/value_objects/counter_value.dart';

// Mock repository for testing
class MockCounterRepository implements ICounterRepository {
  Counter? counterToReturn;

  @override
  Future<Either<Failure, Counter>> getCounter() async {
    return Right(
      counterToReturn ??
          Counter(id: 'counter_id', currentValue: CounterValue(10)),
    );
  }

  @override
  Future<Either<Failure, void>> updateCounter(CounterValue newValue) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> resetCounter() async {
    return const Right(null);
  }
}

void main() {
  late DecrementCounter decrementCounter;
  late MockCounterRepository mockRepo;

  setUp(() {
    mockRepo = MockCounterRepository();
    decrementCounter = DecrementCounter(repository: mockRepo);
  });

  test('should return counter when successful', () async {
    mockRepo.counterToReturn = Counter(
      id: 'counter_id',
      currentValue: CounterValue(10),
    );

    final result = await decrementCounter(const DecrementCounterParams());

    expect(result.isRight(), true);
    final counter = result.getOrElse(
      (failure) => Counter(id: 'counter_id', currentValue: CounterValue(0)),
    );
    expect(counter.currentValue.value, 9); // 10 - 1 = 9
  });
}
