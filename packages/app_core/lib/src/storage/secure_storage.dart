import 'package:fpdart/fpdart.dart';

/// Encrypted key-value storage for secrets (tokens, credentials, keys).
///
/// Backed by the platform keystore (Keychain, Android Keystore, ...).
/// Use [KeyValueStorage] for everything that is not secret: secure storage is
/// slower and some platforms limit its size.
///
/// Implementations may throw on I/O errors; repositories are the boundary
/// that catches and maps them to failures.
///
/// [KeyValueStorage]: package:app_core/src/storage/key_value_storage.dart
abstract interface class SecureStorage {
  /// The secret stored under [key], or `None` when absent.
  Future<Option<String>> read(String key);

  /// Stores [value] under [key], replacing any previous value.
  Future<void> write(String key, String value);

  /// Removes [key]. Does nothing when it is absent.
  Future<void> delete(String key);

  /// Removes every secret stored by the app (e.g. on sign-out).
  Future<void> clear();
}
