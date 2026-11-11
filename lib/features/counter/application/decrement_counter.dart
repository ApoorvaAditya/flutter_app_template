import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../domain/repositories/i_counter_repository.dart';
import '../domain/entities/counter.dart';

/// Use case that decrements the counter.
/// Pure Dart - calls abstract repository and propagates Either result.
class DecrementCounter implements UseCase<DecrementCounterParams, Counter> {
  final ICounterRepository repository;

  DecrementCounter({required this.repository});

  @override
  Future<Either<Failure, Counter>> call(DecrementCounterParams params) async {
    final result = await repository.getCounter();
    return result.fold(
      (failure) => Left(failure),
      (counter) {
        final newValue = counter.currentValue.decrement();
        return repository.updateCounter(newValue).then(
          (updateResult) => updateResult.fold(
            (failure) => Left(failure),
            (_) => Right(counter.copyWith(currentValue: newValue)),
          ),
        );
      },
    );
  }
}

/// Parameters for the decrement use case (currently no params)
class DecrementCounterParams {
  const DecrementCounterParams();
}
