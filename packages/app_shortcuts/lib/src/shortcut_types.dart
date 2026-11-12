import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// A shortcut identifier: lowercase `snake_case`, starts with a letter, 1 to
/// 40 characters. The platform hands it back when the user picks the shortcut.
@immutable
final class ShortcutId {
  const new _(this.value);

  static final RegExp _pattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  /// Validates [input].
  static Either<ValueFailure<String>, ShortcutId> create(String input) =>
      _pattern.hasMatch(input)
      ? right(ShortcutId._(input))
      : left(ValueFailure.invalidFormat(failedValue: input));

  /// The validated id.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ShortcutId && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// One home-screen shortcut: an [id] and a localized, non-blank [title].
@immutable
final class AppShortcut {
  const new _(this.id, this.title);

  /// Longest title the platforms display without truncating badly.
  static const int maxTitleLength = 30;

  /// Validates [title] (trimmed, 1 to [maxTitleLength] characters).
  static Either<ValueFailure<String>, AppShortcut> create(
    ShortcutId id,
    String title,
  ) {
    final trimmed = title.trim();
    return switch (trimmed.length) {
      0 => left(ValueFailure.invalidFormat(failedValue: title)),
      > maxTitleLength => left(
        ValueFailure.aboveMaximum(failedValue: title, max: '$maxTitleLength'),
      ),
      _ => right(AppShortcut._(id, trimmed)),
    };
  }

  /// The identifier handed back on activation.
  final ShortcutId id;

  /// The localized title shown to the user.
  final String title;
}

/// The shortcuts to publish: at most [maxShortcuts], with distinct ids. A set
/// that the platforms would reject or silently truncate cannot be built.
@immutable
final class ShortcutSet {
  const new _(this.shortcuts);

  /// How many shortcuts iOS and Android both show.
  static const int maxShortcuts = 4;

  /// No shortcuts (clears the published ones).
  static const ShortcutSet empty = ShortcutSet._([]);

  /// Validates count and id uniqueness.
  static Either<ValueFailure<int>, ShortcutSet> create(
    List<AppShortcut> shortcuts,
  ) {
    if (shortcuts.length > maxShortcuts) {
      return left(
        ValueFailure.aboveMaximum(
          failedValue: shortcuts.length,
          max: maxShortcuts,
        ),
      );
    }
    final ids = shortcuts.map((s) => s.id).toSet();
    return ids.length == shortcuts.length
        ? right(ShortcutSet._(List.unmodifiable(shortcuts)))
        : left(ValueFailure.invalidFormat(failedValue: shortcuts.length));
  }

  /// The shortcuts, in display order (unmodifiable).
  final List<AppShortcut> shortcuts;
}
