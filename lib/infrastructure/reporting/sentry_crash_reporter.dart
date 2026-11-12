import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// [CrashReporter] backed by Sentry (sentry.io or a self-hosted instance).
///
/// Typestate: production code can only obtain one through [start], which
/// starts the SDK first, so a reporter talking to an uninitialised SDK
/// cannot exist.
final class SentryCrashReporter implements CrashReporter {
  const new _(this._hub);

  /// Wraps [hub] without starting the SDK. Tests only.
  @visibleForTesting
  const new withHub(Hub hub) : this._(hub);

  /// Starts the Sentry SDK and returns a reporter bound to it.
  ///
  /// Personal data is not sent and performance tracing is off; enable them
  /// deliberately per app.
  static Future<SentryCrashReporter> start({
    required HttpUrl dsn,
    required AppEnvironment environment,
    required AppInfo appInfo,
  }) async {
    await SentryFlutter.init(
      (options) => options
        ..dsn = dsn.toString()
        ..environment = environment.name
        ..release = appInfo.release
        ..sendDefaultPii = false
        ..tracesSampleRate = 0,
    );
    return SentryCrashReporter._(HubAdapter());
  }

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
