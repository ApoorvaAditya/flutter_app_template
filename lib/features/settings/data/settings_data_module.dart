import 'package:app_core/app_core.dart';
import 'package:injectable/injectable.dart';

/// DI name of the settings feature's [KeyValueStorage].
const String settingsStorage = 'settings';

/// Registers the settings feature's own storage (its own Hive box), opened
/// before the app starts.
@module
abstract class SettingsDataModule {
  /// The settings feature's isolated store.
  @preResolve
  @singleton
  @Named(settingsStorage)
  Future<KeyValueStorage> settingsKeyValueStorage(
    KeyValueStorageFactory factory,
  ) => factory.open(settingsStorage);
}
