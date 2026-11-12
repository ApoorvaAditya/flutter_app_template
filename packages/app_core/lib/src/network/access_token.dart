import 'package:app_core/src/errors/value_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// A non-empty bearer token without whitespace.
///
/// [toString] is redacted so the token never ends up in logs or crash
/// reports by accident; read [value] only where it is sent.
@immutable
final class AccessToken {
  const new _(this.value);

  static final RegExp _whitespace = RegExp(r'\s');

  /// Validates [input].
  static Either<ValueFailure<String>, AccessToken> create(String input) =>
      input.isEmpty || _whitespace.hasMatch(input)
      // The failed value is not echoed: it may be a real secret.
      ? left(const ValueFailure.invalidFormat(failedValue: '<redacted>'))
      : right(AccessToken._(input));

  /// The raw token.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AccessToken && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'AccessToken(<redacted>)';
}
