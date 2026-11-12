import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// An opaque user identifier for analytics: 1 to 64 characters, no `@` and no
/// whitespace, so an email address or a name cannot be used by accident.
@immutable
final class AnalyticsUserId {
  const new _(this.value);

  static final RegExp _pattern = RegExp(r'^[^@\s]{1,64}$');

  /// Validates [input].
  static Either<ValueFailure<String>, AnalyticsUserId> create(String input) =>
      _pattern.hasMatch(input)
      ? right(AnalyticsUserId._(input))
      // The rejected value is not echoed: it may be personal data.
      : left(const ValueFailure.invalidFormat(failedValue: '<redacted>'));

  /// The validated id.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalyticsUserId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'AnalyticsUserId(<redacted>)';
}
