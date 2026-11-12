import 'package:app_notifications/src/notification_types.dart';

/// Shows local notifications. Never throws. It does not ask for the
/// notification permission: request it first with the permissions package
/// (or the platform's own flow).
abstract interface class NotificationService {
  /// Shows (or replaces) the notification with [id]. Returns whether the
  /// platform accepted it.
  Future<bool> show(NotificationId id, NotificationContent content);

  /// Removes the notification with [id], if it is showing.
  Future<void> cancel(NotificationId id);

  /// Removes every notification of this app.
  Future<void> cancelAll();

  /// The ids of notifications the user tapped, including the one that
  /// launched the app. Buffered until the first (and only) listener
  /// subscribes.
  Stream<NotificationId> get taps;
}
