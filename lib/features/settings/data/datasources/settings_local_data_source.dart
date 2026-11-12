import 'package:fpdart/fpdart.dart';
import 'package:template/features/settings/data/models/settings_model.dart';

/// Local storage contract for settings. Implementations may throw.
abstract interface class SettingsLocalDataSource {
  /// The stored settings, or `None` when nothing is stored.
  Future<Option<SettingsModel>> getSettings();

  /// Stores [model], replacing previous settings.
  Future<void> saveSettings(SettingsModel model);
}
