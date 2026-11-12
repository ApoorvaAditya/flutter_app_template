import 'package:app_core/app_core.dart';

/// Every local store the app uses. One value per feature that persists data.
///
/// Being an enum, the set is closed and duplicate-free at compile time: a
/// feature cannot open a misspelled or colliding store. Add a value when a
/// new feature needs storage.
enum AppStorageNamespace implements StorageNamespace {
  /// The counter feature.
  counter,

  /// App-wide settings.
  settings;

  @override
  String get storageName => name;
}
