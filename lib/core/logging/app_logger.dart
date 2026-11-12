/// Logging contract used by every layer.
///
/// Consumers depend on this interface only, so the backing implementation
/// (console `logger`, Sentry, a file sink, ...) can be swapped in the DI setup
/// without touching any caller.
abstract interface class AppLogger {
  /// Verbose diagnostic output; stripped from release logs by implementations.
  void debug(String message);

  /// Noteworthy but expected events.
  void info(String message);

  /// Unexpected situations the app recovered from.
  void warning(String message, {Object? error, StackTrace? stackTrace});

  /// Failures that should be investigated.
  void error(String message, {Object? error, StackTrace? stackTrace});
}
