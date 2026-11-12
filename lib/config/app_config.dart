import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:template/config/config_failure.dart';

part 'app_config.freezed.dart';

/// Validated build-time configuration. See `config/README.md`.
///
/// Created once in bootstrap and registered in DI; read it by injecting
/// [AppConfig], never via `String.fromEnvironment` elsewhere.
@freezed
abstract class AppConfig with _$AppConfig {
  /// Creates a config from already-validated values.
  const factory({
    required AppEnvironment environment,
    required Uri apiBaseUrl,
    required Option<Uri> sentryDsn,
  }) = _AppConfig;

  /// Reads and validates the values compiled in with
  /// `--dart-define-from-file`.
  static Either<ConfigFailure, AppConfig> fromEnvironment() => parse(
    appEnv: const String.fromEnvironment('APP_ENV'),
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    sentryDsn: const String.fromEnvironment('SENTRY_DSN'),
  );

  /// Validates raw values. Empty strings mean "not provided".
  ///
  /// `APP_ENV` defaults to development, where `API_BASE_URL` defaults to
  /// `http://localhost:8080`; staging and production require it.
  static Either<ConfigFailure, AppConfig> parse({
    required String appEnv,
    required String apiBaseUrl,
    required String sentryDsn,
  }) {
    final environment = appEnv.isEmpty
        ? right<ConfigFailure, AppEnvironment>(AppEnvironment.development)
        : Option.fromNullable(AppEnvironment.values.asNameMap()[appEnv])
              .toEither(() => ConfigFailure.invalid('APP_ENV', appEnv));

    return environment.flatMap(
      (env) =>
          _httpUrl(
            'API_BASE_URL',
            apiBaseUrl.isEmpty && env == AppEnvironment.development
                ? 'http://localhost:8080'
                : apiBaseUrl,
          ).flatMap(
            (api) => _optionalHttpUrl('SENTRY_DSN', sentryDsn).map(
              (dsn) =>
                  AppConfig(environment: env, apiBaseUrl: api, sentryDsn: dsn),
            ),
          ),
    );
  }

  static Either<ConfigFailure, Uri> _httpUrl(String key, String raw) {
    if (raw.isEmpty) return left(ConfigFailure.missing(key));
    final uri = Uri.tryParse(raw);
    final valid =
        uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'http' || uri.scheme == 'https');
    return valid ? right(uri) : left(ConfigFailure.invalid(key, raw));
  }

  static Either<ConfigFailure, Option<Uri>> _optionalHttpUrl(
    String key,
    String raw,
  ) => raw.isEmpty ? right(const None()) : _httpUrl(key, raw).map(Some.new);
}
