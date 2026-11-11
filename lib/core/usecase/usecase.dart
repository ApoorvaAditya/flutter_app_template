import 'package:fpdart/fpdart.dart';
import '../errors/failure.dart';

/// Abstract base class for all use cases.
/// Enforces that every use case returns an Either<Failure, T> result.
/// This ensures all error cases are explicitly handled.
abstract class UseCase<Params, Result> {
  Future<Either<Failure, Result>> call(Params params);
}

/// Marker for use cases with no parameters
class NoParams {}

/// Marker for use cases with no result
class NoResult {}
