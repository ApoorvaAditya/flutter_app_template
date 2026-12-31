import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_title.freezed.dart';

/// Always-valid post title: trimmed, 1 to [maxLength] characters.
///
/// `copyWith` is disabled: it would let callers skip validation.
@Freezed(copyWith: false)
abstract class PostTitle with _$PostTitle {
  const new _();

  const factory _internal(String value) = _PostTitle;

  /// Longest allowed title.
  static const int maxLength = 200;

  /// Trims and validates [input].
  static Either<ValueFailure<String>, PostTitle> create(String input) {
    final trimmed = input.trim();
    return switch (checkRange(trimmed.length, min: 1, max: maxLength)) {
      .below => left(ValueFailure.invalidFormat(failedValue: input)),
      .above => left(
        ValueFailure.aboveMaximum(failedValue: input, max: '$maxLength'),
      ),
      .inside => right(PostTitle._internal(trimmed)),
    };
  }
}
