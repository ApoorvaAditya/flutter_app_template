import 'dart:async';

import 'package:app_notifications/src/notification_service.dart';
import 'package:app_notifications/src/notification_settings.dart';
import 'package:app_notifications/src/notification_types.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

/// [NotificationService] backed by `flutter_local_notifications`.
///
/// Typestate: obtained only through [start], which initialises the plugin and
/// registers the tap handler first, so a launching tap is never missed.
@Singleton(as: NotificationService)
final class LocalNotificationService implements NotificationService {
  new _(this._plugin, this._details, this._taps);

  /// Android channel id (the visible name comes from [NotificationSettings]).
  static const String channelId = 'default';

  /// Initialises the platform plugin with [settings].
  @factoryMethod
  @preResolve
  static Future<LocalNotificationService> start(
    NotificationSettings settings,
  ) => startWith(FlutterLocalNotificationsPlugin(), settings);

  /// [start] with a given [plugin] (for tests).
  @visibleForTesting
  static Future<LocalNotificationService> startWith(
    FlutterLocalNotificationsPlugin plugin,
    NotificationSettings settings,
  ) async {
    final taps = StreamController<NotificationId>();
    try {
      await plugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
          // Permission is requested by the app, at a moment of its choosing.
          iOS: const DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          macOS: const DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          linux: LinuxInitializationSettings(
            defaultActionName: settings.linuxDefaultActionName.value,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final id = response.id;
          if (id == null) return;
          NotificationId.create(id).match((_) {}, taps.add);
        },
      );
    } on Object {
      // The platform has no notification support; show() will report false.
    }
    return LocalNotificationService._(
      plugin,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          settings.channelName.value,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
        linux: const LinuxNotificationDetails(),
      ),
      taps,
    );
  }

  final FlutterLocalNotificationsPlugin _plugin;
  final NotificationDetails _details;
  final StreamController<NotificationId> _taps;

  @override
  Stream<NotificationId> get taps => _taps.stream;

  @override
  Future<bool> show(NotificationId id, NotificationContent content) async {
    try {
      await _plugin.show(
        id: id.value,
        title: content.title.value,
        body: content.body.value,
        notificationDetails: _details,
      );
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> cancel(NotificationId id) async {
    try {
      await _plugin.cancel(id: id.value);
    } on Object {
      // Nothing to cancel on a platform without notifications.
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } on Object {
      // Nothing to cancel on a platform without notifications.
    }
  }
}
