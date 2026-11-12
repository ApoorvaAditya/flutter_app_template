import 'package:app_shortcuts/src/shortcut_types.dart';

/// Publishes home-screen shortcuts and reports which one the user picked.
/// Never throws; on platforms without shortcuts it does nothing.
abstract interface class ShortcutService {
  /// Shortcut activations, including the one that launched the app. Events
  /// are buffered until the first (and only) listener subscribes.
  Stream<ShortcutId> get activations;

  /// Replaces the published shortcuts; [ShortcutSet.empty] clears them.
  Future<void> setShortcuts(ShortcutSet shortcuts);
}
