import 'package:app_core/app_core.dart';
import 'package:dartproptest/dartproptest.dart' show Gen, forAll;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:template/features/settings/data/models/settings_model.dart';
import 'package:template/features/settings/domain/entities/app_settings.dart';
import 'package:template/features/settings/domain/value_objects/language_code.dart';
import 'package:template/features/settings/domain/value_objects/theme_preference.dart';

import '../helpers.dart';

void main() {
  group('LanguageCode', () {
    test('accepts 2-3 lowercase letters', () {
      for (final code in ['en', 'es', 'fil']) {
        expect(LanguageCode.create(code).isRight(), isTrue, reason: code);
      }
    });

    test('rejects anything else', () {
      for (final code in ['', 'e', 'EN', 'en-US', 'engl', '12']) {
        expect(
          LanguageCode.create(code),
          left<ValueFailure<String>, LanguageCode>(
            ValueFailure.invalidFormat(failedValue: code),
          ),
          reason: code,
        );
      }
    });

    test('property: never accepts a string with a non-letter', () {
      expect(
        forAll<String>(
          (String input) =>
              !RegExp('[^a-z]').hasMatch(input) ||
              LanguageCode.create(input).isLeft(),
          [Gen.asciiString(maxLength: 4)],
        ),
        isTrue,
      );
    });
  });

  group('SettingsModel', () {
    test('round-trips every valid settings value', () {
      for (final theme in ThemePreference.values) {
        for (final locale in [AppSettings.defaults.locale, languageOf('es')]) {
          final settings = AppSettings(theme: theme, locale: locale);
          expect(SettingsModel.fromDomain(settings).toDomain(), Some(settings));
        }
      }
    });

    test('invalid stored values give None', () {
      expect(const SettingsModel(theme: 'neon').toDomain(), const None());
      expect(
        const SettingsModel(theme: 'dark', languageCode: 'EN!').toDomain(),
        const None(),
      );
    });
  });
}
