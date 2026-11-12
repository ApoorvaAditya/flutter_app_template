import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/counter/data/datasources/counter_local_data_source.dart';
import 'package:template/features/counter/data/models/counter_model.dart';
import 'package:template/features/counter/domain/entities/counter.dart';
import 'package:template/features/counter/domain/failures/counter_failure.dart';
import 'package:template/features/counter/domain/repositories/i_counter_repository.dart';
import 'package:template/features/counter/domain/value_objects/counter_id.dart';

/// [ICounterRepository] backed by a [CounterLocalDataSource].
///
/// This is the exception boundary: everything the data source throws is
/// caught, logged and mapped to a [CounterFailure].
@LazySingleton(as: ICounterRepository)
final class CounterRepositoryImpl implements ICounterRepository {
  /// Creates the repository.
  new(this._localDataSource, this._logger);

  final CounterLocalDataSource _localDataSource;
  final AppLogger _logger;

  @override
  Future<Either<CounterFailure, Counter>> getCounter() async {
    try {
      final stored = await _localDataSource.getCounter(CounterId.primary.value);
      return stored.match<Either<CounterFailure, Counter>>(
        () => right(Counter.initial()),
        (model) => model.toDomain().toEither(() {
          _logger.warning('Stored counter is invalid: $model');
          return const CounterFailure.corruptedData();
        }),
      );
    } on FormatException catch (error, stackTrace) {
      _logger.error(
        'Stored counter is unreadable',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const CounterFailure.corruptedData());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Failed to read counter',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const CounterFailure.storage());
    }
  }

  @override
  Future<Either<CounterFailure, Unit>> saveCounter(Counter counter) async {
    try {
      await _localDataSource.saveCounter(CounterModel.fromDomain(counter));
      return right(unit);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Failed to save counter',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const CounterFailure.storage());
    }
  }
}
