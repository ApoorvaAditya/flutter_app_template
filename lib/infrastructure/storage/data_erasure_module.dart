import 'package:app_core/app_core.dart';
import 'package:injectable/injectable.dart';
import 'package:template/infrastructure/storage/app_storage_namespace.dart';

/// Registers the eraser behind account deletion and "delete my data".
///
/// It clears every [AppStorageNamespace] store and the secure storage. When
/// the app opts in to a package that keeps its own store (for example
/// `StorePromptsNamespace`, `BiometricsNamespace`), add that package's
/// namespaces to the list so its data is erased too.
@module
abstract class DataErasureModule {
  /// The app-wide eraser.
  @lazySingleton
  LocalDataEraser localDataEraser(
    KeyValueStorageFactory factory,
    SecureStorage secure,
    AppLogger logger,
  ) => StorageDataEraser(
    factory: factory,
    secure: secure,
    namespaces: AppStorageNamespace.values,
    logger: logger,
  );
}
