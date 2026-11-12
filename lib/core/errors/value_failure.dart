import 'package:freezed_annotation/freezed_annotation.dart';

part 'value_failure.freezed.dart';

/// Why a raw input could not become a value object.
///
/// Value objects never throw. Their `create` factories return
/// `Either<ValueFailure<T>, ValueObject>`, so invalid input is a typed outcome
/// the caller must handle instead of an exception that can crash the app.
@freezed
sealed class ValueFailure<T> with _$ValueFailure<T> {
  /// [failedValue] is smaller than the allowed [min].
  const factory ValueFailure.belowMinimum({
    required T failedValue,
    required T min,
  }) = BelowMinimum<T>;

  /// [failedValue] is larger than the allowed [max].
  const factory ValueFailure.aboveMaximum({
    required T failedValue,
    required T max,
  }) = AboveMaximum<T>;
}
