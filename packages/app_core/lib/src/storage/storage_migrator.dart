import 'package:app_core/src/storage/key_value_storage.dart';
import 'package:app_core/src/storage/storage_namespace.dart';
import 'package:fpdart/fpdart.dart';

/// Reserved key holding a store's schema version. Keys starting with `__`
/// belong to the storage layer; features must not use them.
const String storageSchemaVersionKey = '__schema_version';

/// A store's version marker cannot be understood by this app.
sealed class StorageVersionException implements Exception {
  const new();
}

/// The store was written by a **newer** app version than this one.
///
/// Opening it could corrupt data an older shape cannot represent, so opening
/// fails (bootstrap shows the startup error screen) until the app is updated.
final class UnsupportedStorageVersion extends StorageVersionException {
  /// Creates the exception.
  const new({required this.found, required this.known});

  /// Version found in the store.
  final int found;

  /// Newest version this app can read.
  final int known;

  @override
  String toString() =>
      'UnsupportedStorageVersion(found: $found, known: $known)';
}

/// The version marker is not a positive integer.
final class InvalidStorageVersion extends StorageVersionException {
  /// Creates the exception.
  const new(this.raw);

  /// What was stored.
  final String raw;

  @override
  String toString() => 'InvalidStorageVersion($raw)';
}

/// Brings [storage] up to [namespace]'s current schema version.
///
/// - Stores without a marker (fresh installs, and data written before
///   versioning existed) are at version 1.
/// - Pending migrations run in order; the marker is written only after all of
///   them succeeded, so a failure leaves the store retryable. A migration's
///   own exception propagates.
/// - A marker newer than the app throws [UnsupportedStorageVersion]; an
///   unreadable one throws [InvalidStorageVersion].
Future<void> migrateStorage(
  StorageNamespace namespace,
  KeyValueStorage storage,
) async {
  final current = namespace.schemaVersion;
  final marker = await storage.read(storageSchemaVersionKey);
  final stored = switch (marker) {
    None() => 1,
    Some(:final value) => switch (int.tryParse(value)) {
      final int version when version >= 1 => version,
      _ => throw InvalidStorageVersion(value),
    },
  };

  if (stored > current) {
    throw UnsupportedStorageVersion(found: stored, known: current);
  }
  final migrations = namespace.migrations;
  for (var from = stored; from < current; from++) {
    await migrations[from - 1](storage);
  }
  if (marker.isNone() || stored != current) {
    await storage.write(storageSchemaVersionKey, '$current');
  }
}
