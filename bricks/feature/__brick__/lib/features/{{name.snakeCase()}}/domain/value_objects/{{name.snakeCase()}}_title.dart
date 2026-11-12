import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Always-valid {{name.sentenceCase()}} title: trimmed, 1–[maxLength] characters.
@immutable
final class {{name.pascalCase()}}Title {
  const {{name.pascalCase()}}Title._(this.value);

  /// Longest allowed title.
  static const int maxLength = 100;

  /// Trims and validates [input].
  static Either<ValueFailure<String>, {{name.pascalCase()}}Title> create(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return left(ValueFailure.invalidFormat(failedValue: input));
    }
    if (trimmed.length > maxLength) {
      return left(
        ValueFailure.aboveMaximum(failedValue: input, max: '$maxLength'),
      );
    }
    return right({{name.pascalCase()}}Title._(trimmed));
  }

  /// The validated title.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is {{name.pascalCase()}}Title && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => '{{name.pascalCase()}}Title($value)';
}
