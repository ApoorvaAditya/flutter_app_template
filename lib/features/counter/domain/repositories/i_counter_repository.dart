import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/counter.dart';
import '../value_objects/counter_value.dart';

/// Abstract repository interface for counter operations.
/// Defined in domain layer - pure Dart, no Flutter dependencies.
/// Returns `Either<Failure, T>` to ensure all error cases are explicit.
abstract class ICounterRepository {
  /// Retrieves the current counter value.
  /// Returns `Either<Failure, Counter>` - success with counter or failure.
  Future<Either<Failure, Counter>> getCounter();

  /// Updates the counter with a new value.
  /// Returns `Either<Failure, void>` - success or failure.
  Future<Either<Failure, void>> updateCounter(CounterValue newValue);

  /// Resets the counter to zero.
  /// Returns `Either<Failure, void>` - success or failure.
  Future<Either<Failure, void>> resetCounter();
}
