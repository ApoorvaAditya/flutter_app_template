import 'package:app_core/app_core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// [SecureStorage] backed by `flutter_secure_storage` (Keychain on Apple
/// platforms, Keystore-encrypted storage on Android, libsecret on Linux,
/// DPAPI on Windows).
///
/// On web it uses WebCrypto + localStorage, which is **not** a secure
/// enclave: avoid long-lived secrets in web builds.
@LazySingleton(as: SecureStorage)
final class FlutterSecureStorageImpl implements SecureStorage {
  /// Wraps [_storage] (inject a mock in tests).
  new(this._storage);

  /// Production instance used by DI.
  ///
  /// macOS uses the legacy (non-data-protection) keychain: the data
  /// protection keychain needs the `keychain-access-groups` entitlement and a
  /// provisioning profile, which makes unsigned and open-source builds fail.
  /// Switch to `usesDataProtectionKeychain: true` (and add the entitlement) if
  /// the app shares keychain items with another app.
  @factoryMethod
  new create()
    : this(
        const FlutterSecureStorage(
          mOptions: MacOsOptions(usesDataProtectionKeychain: false),
        ),
      );

  final FlutterSecureStorage _storage;

  @override
  Future<Option<String>> read(String key) async =>
      Option.fromNullable(await _storage.read(key: key));

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> clear() => _storage.deleteAll();
}
