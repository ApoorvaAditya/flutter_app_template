import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';

/// A [KeyValueStorage] in a map, for tests.
final class InMemoryStorage implements KeyValueStorage {
  /// Creates the storage, optionally pre-filled with [initial].
  new([Map<String, String> initial = const {}]) : data = {...initial};

  /// The stored entries.
  final Map<String, String> data;

  @override
  Future<Option<String>> read(String key) async =>
      Option.fromNullable(data[key]);

  @override
  Future<void> write(String key, String value) async => data[key] = value;

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<void> clear() async => data.clear();
}
