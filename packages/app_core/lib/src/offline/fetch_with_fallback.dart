import 'package:app_core/src/offline/cached.dart';
import 'package:app_core/src/offline/offline_cache.dart';
import 'package:app_core/src/offline/offline_policy.dart';
import 'package:fpdart/fpdart.dart';

/// Fetches fresh data; when that fails, falls back to the last saved copy.
///
/// - Success: the value is saved (a failed save is only logged) and returned
///   as `Cached.fresh`.
/// - Failure where [fallbackWhen] is true (connectivity or server trouble,
///   not "unauthorized" or "not found"): the saved copy, if there is one,
///   newer than the [policy]'s `maxAge` and readable by [decode], as
///   `Cached.stale`; otherwise the original failure.
/// - Any other failure is returned as it is: old data must not hide a real
///   error such as an expired session.
///
/// [encode] and [decode] turn the value into text and back; a copy that
/// [decode] rejects is removed and counts as missing.
Future<Either<F, Cached<T>>> fetchWithFallback<F, T>({
  required OfflineCache cache,
  required CacheKey key,
  required OfflinePolicy policy,
  required Future<Either<F, T>> Function() fetch,
  required String Function(T value) encode,
  required Option<T> Function(String payload) decode,
  required bool Function(F failure) fallbackWhen,
  DateTime Function()? now,
}) async {
  final clock = now ?? DateTime.now;
  final result = await fetch();
  switch (result) {
    case Right(:final value):
      await cache.write(
        key,
        CacheEntry(payload: encode(value), fetchedAt: clock()),
      );
      return right(Cached.fresh(value));
    case Left(value: final failure):
      if (!fallbackWhen(failure)) return left(failure);
      final entry = await cache.read(key);
      return switch (entry) {
        None() => left(failure),
        Some(:final value) => await _stale(
          cache,
          key,
          policy,
          clock(),
          value,
          decode,
          failure,
        ),
      };
  }
}

Future<Either<F, Cached<T>>> _stale<F, T>(
  OfflineCache cache,
  CacheKey key,
  OfflinePolicy policy,
  DateTime now,
  CacheEntry entry,
  Option<T> Function(String payload) decode,
  F failure,
) async {
  if (now.difference(entry.fetchedAt) > policy.maxAge) return left(failure);
  final value = decode(entry.payload);
  if (value.isNone()) {
    await cache.remove(key);
    return left(failure);
  }
  return right(Cached.stale(value.toNullable() as T, entry.fetchedAt));
}
