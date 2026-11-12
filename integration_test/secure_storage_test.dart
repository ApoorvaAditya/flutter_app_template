import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:integration_test/integration_test.dart';
import 'package:template/infrastructure/storage/flutter_secure_storage_impl.dart';

/// The real platform keystore (Keychain, Keystore, libsecret, ...): write,
/// read, delete and clear a secret. Device-only; the unit tests mock the
/// plugin, so this is what proves the platform setup (entitlements,
/// permissions) is right.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('secrets round-trip through the real keystore', (_) async {
    final SecureStorage storage = FlutterSecureStorageImpl.create();
    const key = 'integration_test/secret';
    addTearDown(() => storage.delete(key));

    expect(await storage.read(key), const None());

    await storage.write(key, 's3cret');
    expect(await storage.read(key), const Some('s3cret'));

    await storage.write(key, 'rotated');
    expect(await storage.read(key), const Some('rotated'));

    await storage.delete(key);
    expect(await storage.read(key), const None());
  });
}
