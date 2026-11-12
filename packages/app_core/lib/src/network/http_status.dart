import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// An HTTP status code in the client-error range (400–499).
@immutable
final class ClientErrorStatus {
  const new _(this.code);

  /// `Some` when [code] is a 4xx status.
  static Option<ClientErrorStatus> fromCode(int code) =>
      code >= 400 && code < 500
      ? Some(ClientErrorStatus._(code))
      : const None();

  /// The status code.
  final int code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClientErrorStatus && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'ClientErrorStatus($code)';
}

/// An HTTP status code in the server-error range (500–599).
@immutable
final class ServerErrorStatus {
  const new _(this.code);

  /// `Some` when [code] is a 5xx status.
  static Option<ServerErrorStatus> fromCode(int code) =>
      code >= 500 && code < 600
      ? Some(ServerErrorStatus._(code))
      : const None();

  /// The status code.
  final int code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServerErrorStatus && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'ServerErrorStatus($code)';
}
