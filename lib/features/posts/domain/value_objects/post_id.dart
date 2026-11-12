import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Always-valid post identifier: a positive integer.
@immutable
final class PostId {
  const new _(this.value);

  /// Validates [input].
  static Either<ValueFailure<int>, PostId> create(int input) => input >= 1
      ? right(PostId._(input))
      : left(ValueFailure.belowMinimum(failedValue: input, min: 1));

  /// The validated id.
  final int value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PostId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'PostId($value)';
}
