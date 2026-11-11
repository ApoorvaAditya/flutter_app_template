import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/counter.dart';
import '../../domain/repositories/i_counter_repository.dart';
import '../../domain/value_objects/counter_value.dart';
import '../datasources/counter_local_data_source.dart';

/// Repository implementation that bridges domain and infrastructure.
/// Catches all exceptions and maps them to domain-level failures.
class CounterRepositoryImpl implements ICounterRepository {
  final CounterLocalDataSource localDataSource;

  CounterRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, Counter>> getCounter() async {
    try {
      final data = await localDataSource.getCounter();
      if (data == null) {
        // Return initial state if no counter exists
        return Right(Counter(id: 'counter_id', currentValue: CounterValue(0)));
      }
      return Right(
        Counter(
          id: data['id'] as String,
          currentValue: CounterValue(data['value'] as int),
        ),
      );
    } catch (e) {
      // Log and map to failure type
      return Left(UnknownFailure('Failed to retrieve counter: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateCounter(CounterValue newValue) async {
    try {
      await localDataSource.saveCounter('counter_id', newValue);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure('Failed to update counter: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> resetCounter() async {
    try {
      await localDataSource.saveCounter('counter_id', CounterValue(0));
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure('Failed to reset counter: $e'));
    }
  }
}
