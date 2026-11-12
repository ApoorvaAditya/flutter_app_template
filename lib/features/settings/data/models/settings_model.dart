import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/value_objects/language_code.dart';
import 'package:template/features/settings/domain/value_objects/locale_preference.dart';
import 'package:template/features/settings/domain/value_objects/theme_preference.dart';

part 'settings_model.freezed.dart';
part 'settings_model.g.dart';

/// Storage representation of [AppSettings]. Raw and unvalidated.
@freezed
abstract class SettingsModel with _$SettingsModel {
  /// Creates a model from raw fields. A `null` [languageCode] means "follow
  /// the system".
  const factory({required String theme, String? languageCode}) = _SettingsModel;

  const new _();

  /// Builds a model from domain [settings]. Cannot fail.
  factory fromDomain(AppSettings settings) => SettingsModel(
    theme: settings.theme.name,
    languageCode: switch (settings.locale) {
      LocaleSystem() => null,
      LocaleLanguage(:final code) => code.value,
    },
  );

  /// Decodes a model from JSON.
  factory fromJson(Map<String, dynamic> json) => _$SettingsModelFromJson(json);

  /// Validates the raw data. `None` when any field is invalid.
  Option<AppSettings> toDomain() =>
      Option.fromNullable(ThemePreference.values.asNameMap()[theme]).flatMap(
        (theme) => _locale().map(
          (locale) => AppSettings(theme: theme, locale: locale),
        ),
      );

  Option<LocalePreference> _locale() => switch (languageCode) {
    null => const Some(LocalePreference.system()),
    final String code => LanguageCode.create(
      code,
    ).toOption().map(LocalePreference.language),
  };
}
