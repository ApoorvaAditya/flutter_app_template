import 'package:fpdart/fpdart.dart';

/// One isolated, local, unencrypted key-value store (e.g. one per feature).
///
/// Obtain instances from `KeyValueStorageFactory.open`; they are ready to use
/// and never need further setup. Data sources depend on this interface only,
/// so the backing technology can be swapped without touching them.
///
/// Not for secrets: tokens and credentials belong in secure storage.
///
/// Implementations may throw on I/O errors; repositories are the boundary
/// that catches and maps them to failures.
abstract interface class KeyValueStorage {
  /// The value stored under [key], or `None` when absent.
  Future<Option<String>> read(String key);

  /// Stores [value] under [key], replacing any previous value.
  Future<void> write(String key, String value);

  /// Removes [key]. Does nothing when it is absent.
  Future<void> delete(String key);

  /// Removes every key in this store.
  Future<void> clear();
}
