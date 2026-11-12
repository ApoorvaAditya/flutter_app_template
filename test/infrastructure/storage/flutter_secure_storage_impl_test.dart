import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/infrastructure/network/secure_storage_access_token_provider.dart';
import 'package:template/infrastructure/storage/flutter_secure_storage_impl.dart';

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage;

void main() {
  late _MockFlutterSecureStorage plugin;
  late FlutterSecureStorageImpl storage;

  setUp(() {
    plugin = _MockFlutterSecureStorage();
    storage = FlutterSecureStorageImpl(plugin);
  });

  test('read wraps absent and present values in Option', () async {
    when(() => plugin.read(key: 'a')).thenAnswer((_) async => null);
    when(() => plugin.read(key: 'b')).thenAnswer((_) async => 'secret');
    expect(await storage.read('a'), const None());
    expect(await storage.read('b'), const Some('secret'));
  });

  test('write, delete and clear delegate to the plugin', () async {
    when(
      () => plugin.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => plugin.delete(key: any(named: 'key'))).thenAnswer((_) async {});
    when(() => plugin.deleteAll()).thenAnswer((_) async {});

    await storage.write('k', 'v');
    await storage.delete('k');
    await storage.clear();

    verify(() => plugin.write(key: 'k', value: 'v')).called(1);
    verify(() => plugin.delete(key: 'k')).called(1);
    verify(() => plugin.deleteAll()).called(1);
  });

  group('SecureStorageAccessTokenProvider', () {
    Future<Option<String>> tokenFor(String? stored) async {
      when(
        () => plugin.read(key: SecureStorageAccessTokenProvider.accessTokenKey),
      ).thenAnswer((_) async => stored);
      final token = await SecureStorageAccessTokenProvider(storage)
          .accessToken();
      return token.map((t) => t.value);
    }

    test('reads the token stored under the agreed key', () async {
      expect(await tokenFor('tkn'), const Some('tkn'));
    });

    test('treats a missing or malformed token as signed out', () async {
      expect(await tokenFor(null), const None());
      expect(await tokenFor(''), const None());
      expect(await tokenFor('has space'), const None());
    });
  });
}
