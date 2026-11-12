import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:template/config/config_failure.dart';

part 'app_config.freezed.dart';

/// Validated build-time configuration. See `config/README.md`.
///
/// Every field is a validated type, so an `AppConfig` with a relative or
/// non-http URL cannot be constructed.
///
/// Created once in bootstrap and registered in DI; read it by injecting
/// [AppConfig], never via `String.fromEnvironment` elsewhere.
@freezed
abstract class AppConfig with _$AppConfig {
  /// Creates a config from already-validated values.
  const factory({
    required AppEnvironment environment,
    required HttpUrl apiBaseUrl,
    required Option<HttpUrl> sentryDsn,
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

  static Either<ConfigFailure, HttpUrl> _httpUrl(String key, String raw) =>
      raw.isEmpty
      ? left(ConfigFailure.missing(key))
      : HttpUrl.create(raw).mapLeft((_) => ConfigFailure.invalid(key, raw));

  static Either<ConfigFailure, Option<HttpUrl>> _optionalHttpUrl(
    String key,
    String raw,
  ) => raw.isEmpty ? right(const None()) : _httpUrl(key, raw).map(Some.new);
}
