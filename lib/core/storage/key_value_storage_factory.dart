import 'package:template/core/storage/key_value_storage.dart';

/// Creates isolated [KeyValueStorage]s, one per namespace (usually one per
/// feature).
///
/// Lifecycle, all inside `configureDependencies()` before `runApp`:
/// 1. [initialize] prepares the storage engine once.
/// 2. Each feature's DI module calls [open] with its namespace; the resulting
///    stores are registered as named singletons.
abstract interface class KeyValueStorageFactory {
  /// Prepares the storage engine. Must complete before [open] is called.
  /// Engines that need no setup complete immediately.
  Future<void> initialize();

  /// Opens (or returns the already-open) store for [namespace].
  ///
  /// [namespace] must be lowercase `snake_case` and unique per feature.
  Future<KeyValueStorage> open(String namespace);
}
