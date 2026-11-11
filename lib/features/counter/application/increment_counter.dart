import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../domain/repositories/i_counter_repository.dart';
import '../domain/entities/counter.dart';

/// Use case that increments the counter.
/// Pure Dart - calls abstract repository and propagates Either result.
class IncrementCounter implements UseCase<IncrementCounterParams, Counter> {
  final ICounterRepository repository;

  IncrementCounter({required this.repository});

  @override
  Future<Either<Failure, Counter>> call(IncrementCounterParams params) async {
    final result = await repository.getCounter();
    return result.fold(
      (failure) => Left(failure),
      (counter) {
        final newValue = counter.currentValue.increment();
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

/// Parameters for the increment use case (currently no params)
class IncrementCounterParams {
  const IncrementCounterParams();
}
