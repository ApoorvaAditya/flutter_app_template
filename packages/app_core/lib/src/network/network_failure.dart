import 'package:app_core/src/network/http_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'network_failure.freezed.dart';

/// Every way a network call can fail, independent of the HTTP library.
///
/// Feature failures wrap it (e.g. `ProfileFailure.network(NetworkFailure)`)
/// so the UI can show one consistent message per case.
@freezed
sealed class NetworkFailure with _$NetworkFailure {
  /// The device is offline or the host is unreachable.
  const factory noConnection() = NetworkNoConnection;

  /// Connecting, sending or receiving took too long.
  const factory timeout() = NetworkTimeout;

  /// 401: credentials are missing or expired.
  const factory unauthorized() = NetworkUnauthorized;

  /// 403: authenticated but not allowed.
  const factory forbidden() = NetworkForbidden;

  /// 404: the resource does not exist.
  const factory notFound() = NetworkNotFound;

  /// Any other 4xx: the request was rejected.
  const factory clientError(ClientErrorStatus status) = NetworkClientError;

  /// 5xx: the server failed.
  const factory serverError(ServerErrorStatus status) = NetworkServerError;

  /// The response could not be parsed into the expected shape.
  const factory badResponse() = NetworkBadResponse;

  /// The request was cancelled by the app.
  const factory cancelled() = NetworkCancelled;

  /// The TLS certificate was rejected.
  const factory badCertificate() = NetworkBadCertificate;

  /// Anything else.
  const factory unexpected() = NetworkUnexpected;
}
