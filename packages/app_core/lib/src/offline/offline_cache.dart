import 'dart:convert';

import 'package:app_core/src/errors/value_failure.dart';
import 'package:app_core/src/logging/app_logger.dart';
import 'package:app_core/src/storage/key_value_storage.dart';
import 'package:app_core/src/storage/local_data_eraser.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'offline_cache.freezed.dart';

/// Names one saved copy: lowercase letters, digits and `_ . : -`, 1 to 100
/// characters (`posts.latest`).
///
/// `copyWith` is disabled: it would let callers skip validation.
@Freezed(copyWith: false)
abstract class CacheKey with _$CacheKey {
  const new _();

  const factory _internal(String value) = _CacheKey;

  static final RegExp _pattern = RegExp(r'^[a-z0-9_.:-]{1,100}$');

  /// Validates [input].
  static Either<ValueFailure<String>, CacheKey> create(String input) =>
      _pattern.hasMatch(input)
      ? right(CacheKey._internal(input))
      : left(ValueFailure.invalidFormat(failedValue: input));
}

/// A saved copy: the text that was stored and when it was fetched.
@freezed
abstract class CacheEntry with _$CacheEntry {
  /// Creates an entry.
  const factory({required String payload, required DateTime fetchedAt}) =
      _CacheEntry;
}

/// Saved copies of fetched data, for use when the network is not available.
/// Never throws. It is also a [LocalDataEraser], so "delete my data" clears
/// it too.
abstract interface class OfflineCache implements LocalDataEraser {
  /// The saved copy for [key], if there is a readable one.
  Future<Option<CacheEntry>> read(CacheKey key);

  /// Saves [entry] under [key]. A failure is logged, never thrown: not being
  /// able to cache must not break a successful fetch.
  Future<void> write(CacheKey key, CacheEntry entry);

  /// Forgets the copy for [key].
  Future<void> remove(CacheKey key);

  /// Clears every saved copy ("clear offline data").
  Future<Either<ErasureFailure, Unit>> clear();
}

/// [OfflineCache] kept in a [KeyValueStorage]. A copy that cannot be decoded
/// counts as missing (and is removed).
final class StorageOfflineCache implements OfflineCache {
  /// Stores copies in the given storage.
  const new(this._storage, this._logger);

  final KeyValueStorage _storage;
  final AppLogger _logger;

  @override
  Future<Option<CacheEntry>> read(CacheKey key) async {
    try {
      final raw = await _storage.read(key.value);
      return await raw.match(() async => const None(), (text) async {
        final entry = _decode(text);
        if (entry.isNone()) await _storage.delete(key.value);
        return entry;
      });
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not read an offline copy',
        error: error,
        stackTrace: stackTrace,
      );
      return const None();
    }
  }

  static Option<CacheEntry> _decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      final payload = json['payload'];
      final at = DateTime.tryParse('${json['at']}');
      return payload is String && at != null
          ? Some(CacheEntry(payload: payload, fetchedAt: at))
          : const None();
    } on Object {
      return const None();
    }
  }

  @override
  Future<void> write(CacheKey key, CacheEntry entry) async {
    try {
      await _storage.write(
        key.value,
        jsonEncode({
          'payload': entry.payload,
          'at': entry.fetchedAt.toIso8601String(),
        }),
      );
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not save an offline copy',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> remove(CacheKey key) async {
    try {
      await _storage.delete(key.value);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not remove an offline copy',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<Either<ErasureFailure, Unit>> clear() async {
    try {
      await _storage.clear();
      return right(unit);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not clear the offline copies',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const ErasureFailure.incomplete());
    }
  }

  @override
  Future<Either<ErasureFailure, Unit>> erase() => clear();
}
