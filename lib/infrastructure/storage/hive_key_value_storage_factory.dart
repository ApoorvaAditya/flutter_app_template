import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:template/core/storage/key_value_storage.dart';
import 'package:template/core/storage/key_value_storage_factory.dart';
import 'package:template/infrastructure/storage/hive_key_value_storage.dart';

/// [KeyValueStorageFactory] that gives each namespace its own Hive box.
@Singleton(as: KeyValueStorageFactory)
final class HiveKeyValueStorageFactory implements KeyValueStorageFactory {
  /// Creates the factory on top of [_hive]. [_initHive] prepares Hive before
  /// any box is opened (injected so tests can skip platform setup).
  HiveKeyValueStorageFactory(this._hive, {required this._initHive});

  /// Production instance used by DI: the global [Hive], initialised with
  /// `Hive.initFlutter`.
  @factoryMethod
  HiveKeyValueStorageFactory.create() : this(Hive, initHive: Hive.initFlutter);

  final HiveInterface _hive;
  final Future<void> Function() _initHive;
  bool _initialized = false;

  @override
  @PostConstruct(preResolve: true)
  Future<void> initialize() async {
    if (_initialized) return;
    await _initHive();
    _initialized = true;
  }

  @override
  Future<KeyValueStorage> open(String namespace) async {
    if (!_initialized) {
      throw StateError('initialize() must complete before open()');
    }
    return HiveKeyValueStorage(await _hive.openBox<String>(namespace));
  }
}
