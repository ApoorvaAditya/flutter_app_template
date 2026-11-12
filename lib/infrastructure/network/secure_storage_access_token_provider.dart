import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Default [AccessTokenProvider]: reads the token an auth feature stored
/// under [accessTokenKey] in [SecureStorage].
///
/// Replace it with an implementation that refreshes expired tokens once the
/// app has an auth feature.
@LazySingleton(as: AccessTokenProvider)
final class SecureStorageAccessTokenProvider implements AccessTokenProvider {
  /// Reads tokens from [_storage].
  new(this._storage);

  /// Secure-storage key holding the current access token.
  static const String accessTokenKey = 'auth/access_token';

  final SecureStorage _storage;

  @override
  Future<Option<String>> accessToken() => _storage.read(accessTokenKey);
}
