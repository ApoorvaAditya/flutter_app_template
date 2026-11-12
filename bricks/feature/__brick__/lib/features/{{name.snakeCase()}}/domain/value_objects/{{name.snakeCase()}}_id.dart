import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Always-valid {{name.sentenceCase()}} identifier: 1–64 chars of `a-z`, `0-9`, `_`, `-`.
@immutable
final class {{name.pascalCase()}}Id {
  const {{name.pascalCase()}}Id._(this.value);

  /// The feature's default record.
  static const {{name.pascalCase()}}Id primary = {{name.pascalCase()}}Id._('primary');

  static final RegExp _pattern = RegExp(r'^[a-z0-9][a-z0-9_-]{0,63}$');

  /// Validates [input].
  static Either<ValueFailure<String>, {{name.pascalCase()}}Id> create(String input) =>
      _pattern.hasMatch(input)
      ? right({{name.pascalCase()}}Id._(input))
      : left(ValueFailure.invalidFormat(failedValue: input));

  /// The validated identifier.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is {{name.pascalCase()}}Id && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => '{{name.pascalCase()}}Id($value)';
}
