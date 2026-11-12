import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:template/core/usecase/usecase.dart';
import 'package:template/features/counter/application/update_counter.dart';
import 'package:template/features/counter/domain/entities/counter.dart';
import 'package:template/features/counter/domain/failures/counter_failure.dart';
import 'package:template/features/counter/domain/repositories/i_counter_repository.dart';

/// Decreases the saved counter by one.
@injectable
class DecrementCounter implements UseCase<CounterFailure, Counter, NoParams> {
  /// Creates the use case on top of [_repository].
  const DecrementCounter(this._repository);

  final ICounterRepository _repository;

  @override
  Future<Either<CounterFailure, Counter>> call(NoParams params) =>
      updateCounter(_repository, (value) => value.decrement());
}
