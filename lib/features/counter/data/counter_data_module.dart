import 'package:injectable/injectable.dart';
import 'package:template/core/storage/key_value_storage.dart';
import 'package:template/core/storage/key_value_storage_factory.dart';

/// DI name of the counter feature's [KeyValueStorage].
const String counterStorage = 'counter';

/// Registers the counter feature's own storage.
///
/// `@preResolve` makes `configureDependencies()` open the store before the
/// app starts, alongside every other feature's store.
@module
abstract class CounterDataModule {
  /// The counter feature's isolated store (its own Hive box).
  @preResolve
  @singleton
  @Named(counterStorage)
  Future<KeyValueStorage> counterKeyValueStorage(
    KeyValueStorageFactory factory,
  ) => factory.open(counterStorage);
}
