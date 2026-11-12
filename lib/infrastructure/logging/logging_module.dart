import 'package:app_core/app_core.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:template/infrastructure/logging/console_app_logger.dart';
import 'package:template/infrastructure/logging/crash_reporting_app_logger.dart';

/// Wires the app's [AppLogger]: console output plus crash reporting.
@module
abstract class LoggingModule {
  /// The app-wide logger.
  @lazySingleton
  AppLogger appLogger(CrashReporter reporter) =>
      CrashReportingAppLogger(ConsoleAppLogger(Logger()), reporter);
}
