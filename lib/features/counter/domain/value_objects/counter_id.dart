import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Always-valid counter identifier: 1–64 chars of `a-z`, `0-9`, `_`, `-`,
/// starting with a letter or digit.
@immutable
final class CounterId {
  const new _(this.value);

  /// The app's single counter.
  static const CounterId primary = CounterId._('counter');

  static final RegExp _pattern = RegExp(r'^[a-z0-9][a-z0-9_-]{0,63}$');

  /// Validates [input].
  static Either<ValueFailure<String>, CounterId> create(String input) =>
      _pattern.hasMatch(input)
      ? right(CounterId._(input))
      : left(ValueFailure.invalidFormat(failedValue: input));

  /// The validated identifier.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CounterId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'CounterId($value)';
}
