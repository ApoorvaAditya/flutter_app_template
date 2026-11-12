import 'package:flutter_test/flutter_test.dart';
import 'package:template/features/settings/domain/value_objects/language_code.dart';
import 'package:template/features/settings/domain/value_objects/locale_preference.dart';

/// A valid [LanguageCode]; fails the test if [code] is invalid.
LanguageCode languageCodeOf(String code) =>
    LanguageCode.create(code).getOrElse((f) => fail('$f'));

/// A [LocalePreference] forcing [code].
LocalePreference languageOf(String code) =>
    LocalePreference.language(languageCodeOf(code));
