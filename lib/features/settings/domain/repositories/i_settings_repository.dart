import 'package:fpdart/fpdart.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/failures/settings_failure.dart';

/// Persistence contract for [AppSettings]. Never throws.
abstract interface class ISettingsRepository {
  /// The saved settings, or [AppSettings.defaults] when nothing is saved.
  Future<Either<SettingsFailure, AppSettings>> getSettings();

  /// Persists [settings].
  Future<Either<SettingsFailure, Unit>> saveSettings(AppSettings settings);
}
