import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Always-valid post title: trimmed, 1 to [maxLength] characters.
@immutable
final class PostTitle {
  const new _(this.value);

  /// Longest allowed title.
  static const int maxLength = 200;

  /// Trims and validates [input].
  static Either<ValueFailure<String>, PostTitle> create(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return left(ValueFailure.invalidFormat(failedValue: input));
    }
    if (trimmed.length > maxLength) {
      return left(
        ValueFailure.aboveMaximum(failedValue: input, max: '$maxLength'),
      );
    }
    return right(PostTitle._(trimmed));
  }

  /// The validated title.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PostTitle && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'PostTitle($value)';
}
