import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:template/features/settings/data/datasources/settings_local_data_source_impl.dart';
import 'package:template/features/settings/data/models/settings_model.dart';
import 'package:template/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/failures/settings_failure.dart';
import 'package:template/features/settings/domain/value_objects/theme_preference.dart';

import '../helpers.dart';

class _MockDataSource extends Mock implements SettingsLocalDataSource;

class _MockStorage extends Mock implements KeyValueStorage;

class _MockLogger extends Mock implements AppLogger;

void main() {
  group('SettingsLocalDataSourceImpl', () {
    late _MockStorage storage;
    late SettingsLocalDataSourceImpl dataSource;

    setUp(() {
      storage = _MockStorage();
      dataSource = SettingsLocalDataSourceImpl(storage);
    });

    test('reads and decodes the settings document', () async {
      when(() => storage.read(SettingsLocalDataSourceImpl.key)).thenAnswer(
        (_) async => const Some('{"theme":"dark","languageCode":"es"}'),
      );
      expect(
        await dataSource.getSettings(),
        const Some(SettingsModel(theme: 'dark', languageCode: 'es')),
      );
    });

    test('writes the settings document as JSON', () async {
      when(() => storage.write(any(), any())).thenAnswer((_) async {});
      await dataSource.saveSettings(const SettingsModel(theme: 'light'));
      verify(
        () => storage.write(
          SettingsLocalDataSourceImpl.key,
          '{"theme":"light","languageCode":null}',
        ),
      ).called(1);
    });
  });

  group('SettingsRepositoryImpl', () {
    late _MockDataSource dataSource;
    late SettingsRepositoryImpl repository;

    setUpAll(() => registerFallbackValue(const SettingsModel(theme: '')));

    setUp(() {
      dataSource = _MockDataSource();
      repository = SettingsRepositoryImpl(dataSource, _MockLogger());
    });

    test('returns defaults when nothing is stored', () async {
      when(() => dataSource.getSettings())
          .thenAnswer((_) async => const None());
      expect(
        await repository.getSettings(),
        right<SettingsFailure, AppSettings>(AppSettings.defaults),
      );
    });

    test('returns stored settings', () async {
      when(() => dataSource.getSettings()).thenAnswer(
        (_) async =>
            const Some(SettingsModel(theme: 'dark', languageCode: 'es')),
      );
      expect(
        await repository.getSettings(),
        right<SettingsFailure, AppSettings>(
          AppSettings(theme: ThemePreference.dark, locale: languageOf('es')),
        ),
      );
    });

    test('invalid or unreadable data is corruptedData', () async {
      when(() => dataSource.getSettings())
          .thenAnswer((_) async => const Some(SettingsModel(theme: 'neon')));
      expect(
        await repository.getSettings(),
        left<SettingsFailure, AppSettings>(
          const SettingsFailure.corruptedData(),
        ),
      );

      when(() => dataSource.getSettings())
          .thenThrow(const FormatException('bad'));
      expect(
        await repository.getSettings(),
        left<SettingsFailure, AppSettings>(
          const SettingsFailure.corruptedData(),
        ),
      );
    });

    test('other errors are storage failures', () async {
      when(() => dataSource.getSettings()).thenThrow(Exception('disk'));
      expect(
        await repository.getSettings(),
        left<SettingsFailure, AppSettings>(const SettingsFailure.storage()),
      );

      when(() => dataSource.saveSettings(any())).thenThrow(Exception('disk'));
      expect(
        await repository.saveSettings(AppSettings.defaults),
        left<SettingsFailure, Unit>(const SettingsFailure.storage()),
      );
    });
  });
}
