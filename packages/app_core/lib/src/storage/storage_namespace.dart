/// Identifies one isolated `KeyValueStorage`.
///
/// Implement it with an **enum** so the set of namespaces is closed and
/// duplicate-free at compile time:
///
/// ```dart
/// enum AppStorageNamespace implements StorageNamespace {
///   counter,
///   settings;
///
///   @override
///   String get storageName => name;
/// }
/// ```
///
/// Optional packages use their own enum and prefix names with the package
/// name (e.g. `analytics_queue`) so they never collide with the app's.
abstract interface class StorageNamespace {
  /// Name of the underlying store (e.g. the Hive box). Lower camel case
  /// identifiers, as produced by enum value names.
  String get storageName;
}
