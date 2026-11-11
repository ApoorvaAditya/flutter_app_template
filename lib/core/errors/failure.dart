/// Base failure class for the domain layer.
/// All failures extend this class, providing a unified error handling approach.
abstract class Failure {
  final String? message;

  const Failure({this.message});
}

/// Server-related failures (network errors, HTTP errors, server errors)
class ServerFailure extends Failure {
  const ServerFailure([String message = '']) : super(message: message);

  @override
  String toString() => 'ServerFailure: $message';
}

/// Cache-related failures (local storage issues)
class CacheFailure extends Failure {
  const CacheFailure([String message = '']) : super(message: message);

  @override
  String toString() => 'CacheFailure: $message';
}

/// Unknown failures (unhandled exceptions, unexpected errors)
class UnknownFailure extends Failure {
  const UnknownFailure([String message = '']) : super(message: message);

  @override
  String toString() => 'UnknownFailure: $message';
}

/// Authentication-specific failures (invalid credentials, unauthorized access)
class AuthenticationFailure extends Failure {
  const AuthenticationFailure([String message = '']) : super(message: message);

  @override
  String toString() => 'AuthenticationFailure: $message';
}
