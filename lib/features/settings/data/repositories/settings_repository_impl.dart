import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:template/features/settings/data/models/settings_model.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/failures/settings_failure.dart';
import 'package:template/features/settings/domain/repositories/i_settings_repository.dart';

/// [ISettingsRepository] backed by a [SettingsLocalDataSource].
/// Exception boundary: catches everything and maps it to [SettingsFailure].
@LazySingleton(as: ISettingsRepository)
final class SettingsRepositoryImpl implements ISettingsRepository {
  /// Creates the repository.
  new(this._localDataSource, this._logger);

  final SettingsLocalDataSource _localDataSource;
  final AppLogger _logger;

  @override
  Future<Either<SettingsFailure, AppSettings>> getSettings() async {
    try {
      final stored = await _localDataSource.getSettings();
      return stored.match<Either<SettingsFailure, AppSettings>>(
        () => right(AppSettings.defaults),
        (model) => model.toDomain().toEither(() {
          _logger.warning('Stored settings are invalid: $model');
          return const SettingsFailure.corruptedData();
        }),
      );
    } on FormatException catch (error, stackTrace) {
      _logger.error(
        'Stored settings are unreadable',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const SettingsFailure.corruptedData());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Failed to read settings',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const SettingsFailure.storage());
    }
  }

  @override
  Future<Either<SettingsFailure, Unit>> saveSettings(
    AppSettings settings,
  ) async {
    try {
      await _localDataSource.saveSettings(SettingsModel.fromDomain(settings));
      return right(unit);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Failed to save settings',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const SettingsFailure.storage());
    }
  }
}
