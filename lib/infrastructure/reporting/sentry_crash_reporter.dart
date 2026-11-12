import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// [CrashReporter] backed by Sentry (sentry.io or a self-hosted instance).
///
/// Created by `ReportingModule` only when `SENTRY_DSN` is configured, after
/// [initSentry] has run.
final class SentryCrashReporter implements CrashReporter {
  /// Reports through [_hub] (`HubAdapter()` in production, a mock in tests).
  new(this._hub);

  final Hub _hub;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
  }) async {
    try {
      await _hub.captureException(
        error,
        stackTrace: stackTrace,
        message: SentryMessage(reason),
      );
    } on Object {
      // Reporting must never take the app down.
    }
  }

  @override
  Future<void> addBreadcrumb(String message) async {
    try {
      await _hub.addBreadcrumb(Breadcrumb(message: message));
    } on Object {
      // Reporting must never take the app down.
    }
  }

  @override
  Future<void> setUserId(Option<String> userId) async {
    try {
      await _hub.configureScope(
        (scope) =>
            scope.setUser(userId.match(() => null, (id) => SentryUser(id: id))),
      );
    } on Object {
      // Reporting must never take the app down.
    }
  }
}

/// Starts the Sentry SDK. Personal data is not sent and performance tracing
/// is off; enable it deliberately per app.
Future<void> initSentry({
  required Uri dsn,
  required AppEnvironment environment,
  required AppInfo appInfo,
}) => SentryFlutter.init(
  (options) => options
    ..dsn = dsn.toString()
    ..environment = environment.name
    ..release = appInfo.release
    ..sendDefaultPii = false
    ..tracesSampleRate = 0,
);
