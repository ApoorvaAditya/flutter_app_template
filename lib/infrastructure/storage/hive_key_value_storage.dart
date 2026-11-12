import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// [KeyValueStorage] backed by one already-open Hive box.
///
/// Created by `HiveKeyValueStorageFactory`; the box is opened once at startup
/// and this reference is reused for every read and write.
final class HiveKeyValueStorage implements KeyValueStorage {
  /// Wraps the open [_box].
  const new(this._box);

  final Box<String> _box;

  @override
  Future<Option<String>> read(String key) async =>
      Option.fromNullable(_box.get(key));

  @override
  Future<void> write(String key, String value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<void> clear() async {
    await _box.clear();
  }
}
