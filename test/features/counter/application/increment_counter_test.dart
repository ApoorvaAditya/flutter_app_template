import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:template/core/errors/failure.dart';
import 'package:template/features/counter/application/increment_counter.dart';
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
          Counter(id: 'counter_id', currentValue: CounterValue(0)),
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
  late IncrementCounter incrementCounter;
  late MockCounterRepository mockRepo;

  setUp(() {
    mockRepo = MockCounterRepository();
    incrementCounter = IncrementCounter(repository: mockRepo);
  });

  test('should return counter when successful', () async {
    mockRepo.counterToReturn = Counter(
      id: 'counter_id',
      currentValue: CounterValue(5),
    );

    final result = await incrementCounter(const IncrementCounterParams());

    expect(result.isRight(), true);
    final counter = result.getOrElse(
      (failure) => Counter(id: 'counter_id', currentValue: CounterValue(0)),
    );
    expect(counter.currentValue.value, 6); // 5 + 1 = 6
  });
}
