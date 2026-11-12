import 'package:app_core/app_core.dart';
import 'package:injectable/injectable.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:template/config/app_config.dart';
import 'package:template/infrastructure/reporting/no_op_crash_reporter.dart';
import 'package:template/infrastructure/reporting/sentry_crash_reporter.dart';

/// Chooses the [CrashReporter] from config: Sentry when `SENTRY_DSN` is set,
/// otherwise a no-op. Sentry is started before the app runs so startup
/// crashes are captured too.
@module
abstract class ReportingModule {
  /// The app's crash reporter.
  @preResolve
  @singleton
  Future<CrashReporter> crashReporter(AppConfig config, AppInfo appInfo) =>
      config.sentryDsn.match(() async => const NoOpCrashReporter(), (
        dsn,
      ) async {
        await initSentry(
          dsn: dsn,
          environment: config.environment,
          appInfo: appInfo,
        );
        return SentryCrashReporter(HubAdapter());
      });
}
