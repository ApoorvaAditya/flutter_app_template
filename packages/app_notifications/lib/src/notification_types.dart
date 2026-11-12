import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// Notification text: trimmed, 1 to [maxLength] characters. Used for titles,
/// bodies and the Android channel name, so a blank notification cannot be
/// shown.
@immutable
final class NotificationText {
  const new _(this.value);

  /// Longest allowed text.
  static const int maxLength = 500;

  /// Trims and validates [input].
  static Either<ValueFailure<String>, NotificationText> create(String input) {
    final trimmed = input.trim();
    return switch (trimmed.length) {
      0 => left(ValueFailure.invalidFormat(failedValue: input)),
      > maxLength => left(
        ValueFailure.aboveMaximum(failedValue: input, max: '$maxLength'),
      ),
      _ => right(NotificationText._(trimmed)),
    };
  }

  /// The validated text.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationText && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// A notification identifier: a positive 31-bit integer (the platforms'
/// limit). Showing a notification with the same id replaces the previous one.
@immutable
final class NotificationId {
  const new _(this.value);

  /// Largest id the platforms accept.
  static const int maxValue = 2147483647;

  /// Validates [input].
  static Either<ValueFailure<int>, NotificationId> create(int input) =>
      switch (input) {
        < 1 => left(ValueFailure.belowMinimum(failedValue: input, min: 1)),
        > maxValue => left(
          ValueFailure.aboveMaximum(failedValue: input, max: maxValue),
        ),
        _ => right(NotificationId._(input)),
      };

  /// The validated id.
  final int value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is NotificationId && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// What to show.
@immutable
final class NotificationContent {
  /// Creates content from validated texts.
  const new({required this.title, required this.body});

  /// The headline.
  final NotificationText title;

  /// The message.
  final NotificationText body;
}
