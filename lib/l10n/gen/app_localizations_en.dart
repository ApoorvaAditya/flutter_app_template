// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DDD Template';

  @override
  String get counterAppBarTitle => 'Counter';

  @override
  String get counterValueLabel => 'Current value';

  @override
  String counterValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String counterValueSemanticLabel(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return 'Current value: $valueString';
  }

  @override
  String get counterIncrementTooltip => 'Increase counter';

  @override
  String get counterDecrementTooltip => 'Decrease counter';

  @override
  String get counterKeyboardHint =>
      'Use the arrow keys or + and − to change the value';

  @override
  String get counterErrorStorage =>
      'Couldn\'t access saved data. Please try again.';

  @override
  String get counterErrorCorruptedData =>
      'Saved counter data couldn\'t be read.';

  @override
  String counterErrorBelowMinimum(int min) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);

    return 'The counter can\'t go below $minString.';
  }

  @override
  String counterErrorAboveMaximum(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'The counter can\'t go above $maxString.';
  }

  @override
  String get loadingSemanticLabel => 'Loading';

  @override
  String get retryButtonLabel => 'Try again';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'The page you\'re looking for doesn\'t exist.';

  @override
  String get goHomeButtonLabel => 'Go to home';

  @override
  String get startupErrorMessage =>
      'The app couldn\'t start. Please close it and try again.';
}
