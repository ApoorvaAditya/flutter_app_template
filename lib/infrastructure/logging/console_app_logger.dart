import 'package:app_core/app_core.dart';
import 'package:logger/logger.dart';

/// [AppLogger] backed by the `logger` package (console output).
final class ConsoleAppLogger implements AppLogger {
  /// Creates a logger that writes through [_logger].
  new(this._logger);

  final Logger _logger;

  @override
  void debug(String message) => _logger.d(message);

  @override
  void info(String message) => _logger.i(message);

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _logger.w(message, error: error, stackTrace: stackTrace);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
