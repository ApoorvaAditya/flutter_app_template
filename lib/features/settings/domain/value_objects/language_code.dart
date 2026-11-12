import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Always-valid ISO 639 language code (2–3 lowercase letters, e.g. `en`).
///
/// Whether the app actually ships a translation for it is a presentation
/// concern; the domain only guarantees the shape.
@immutable
final class LanguageCode {
  const new _(this.value);

  static final RegExp _pattern = RegExp(r'^[a-z]{2,3}$');

  /// Validates [input] and returns a [ValueFailure] or a valid code.
  static Either<ValueFailure<String>, LanguageCode> create(String input) =>
      _pattern.hasMatch(input)
      ? right(LanguageCode._(input))
      : left(ValueFailure.invalidFormat(failedValue: input));

  /// The validated code.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is LanguageCode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'LanguageCode($value)';
}
