import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// A window size in logical pixels: finite, and 200 to 20000 in each
/// dimension (smaller or larger windows are unusable or rejected).
@immutable
final class WindowSize {
  const new _(this.width, this.height);

  static const double _min = 200;
  static const double _max = 20000;

  /// Validates [width] and [height].
  static Either<ValueFailure<double>, WindowSize> create(
    double width,
    double height,
  ) {
    for (final value in [width, height]) {
      if (!value.isFinite || value < _min) {
        return left(ValueFailure.belowMinimum(failedValue: value, min: _min));
      }
      if (value > _max) {
        return left(ValueFailure.aboveMaximum(failedValue: value, max: _max));
      }
    }
    return right(WindowSize._(width, height));
  }

  /// Width in logical pixels.
  final double width;

  /// Height in logical pixels.
  final double height;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WindowSize && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(width, height);
}

/// How the main window starts: a non-blank [title], an initial [size] and an
/// optional [minimumSize] that is never larger than [size].
@immutable
final class DesktopWindowConfig {
  const new _(this.title, this.size, this.minimumSize);

  /// Validates the combination.
  static Either<ValueFailure<String>, DesktopWindowConfig> create({
    required String title,
    required WindowSize size,
    Option<WindowSize> minimumSize = const None(),
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return left(ValueFailure.invalidFormat(failedValue: title));
    }
    final tooBig = minimumSize.match(
      () => false,
      (min) => min.width > size.width || min.height > size.height,
    );
    return tooBig
        ? left(const ValueFailure.invalidFormat(failedValue: 'minimum > size'))
        : right(DesktopWindowConfig._(trimmed, size, minimumSize));
  }

  /// The window title.
  final String title;

  /// The initial size.
  final WindowSize size;

  /// The smallest size the user can resize to.
  final Option<WindowSize> minimumSize;
}

/// Identifies a tray menu entry: lowercase `snake_case`, 1 to 40 characters.
@immutable
final class TrayItemId {
  const new _(this.value);

  static final RegExp _pattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  /// Validates [input].
  static Either<ValueFailure<String>, TrayItemId> create(String input) =>
      _pattern.hasMatch(input)
      ? right(TrayItemId._(input))
      : left(ValueFailure.invalidFormat(failedValue: input));

  /// The validated id.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TrayItemId && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// One tray menu entry.
@immutable
final class TrayItem {
  const new _(this.id, this.label);

  /// Validates [label] (trimmed, non-blank).
  static Either<ValueFailure<String>, TrayItem> create(
    TrayItemId id,
    String label,
  ) {
    final trimmed = label.trim();
    return trimmed.isEmpty
        ? left(ValueFailure.invalidFormat(failedValue: label))
        : right(TrayItem._(id, trimmed));
  }

  /// Identifier reported when the entry is chosen.
  final TrayItemId id;

  /// The localized label.
  final String label;
}

/// The tray (menu bar) icon: an icon asset, a tooltip, and at least one menu
/// entry, with distinct ids.
@immutable
final class TrayConfig {
  const new _(this.iconAsset, this.tooltip, this.items);

  /// Validates the combination.
  static Either<ValueFailure<String>, TrayConfig> create({
    required String iconAsset,
    required String tooltip,
    required List<TrayItem> items,
  }) {
    if (iconAsset.trim().isEmpty) {
      return left(ValueFailure.invalidFormat(failedValue: iconAsset));
    }
    if (items.isEmpty ||
        items.map((i) => i.id).toSet().length != items.length) {
      return left(const ValueFailure.invalidFormat(failedValue: 'items'));
    }
    return right(
      TrayConfig._(iconAsset.trim(), tooltip.trim(), List.unmodifiable(items)),
    );
  }

  /// Flutter asset path of the icon.
  final String iconAsset;

  /// Tooltip shown on hover (may be empty).
  final String tooltip;

  /// The menu entries (unmodifiable).
  final List<TrayItem> items;
}
