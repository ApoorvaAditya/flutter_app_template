// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Plantilla DDD';

  @override
  String get counterAppBarTitle => 'Contador';

  @override
  String get counterValueLabel => 'Valor actual';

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

    return 'Valor actual: $valueString';
  }

  @override
  String get counterIncrementTooltip => 'Aumentar contador';

  @override
  String get counterDecrementTooltip => 'Disminuir contador';

  @override
  String get counterKeyboardHint =>
      'Usa las flechas o + y − para cambiar el valor';

  @override
  String get counterErrorStorage =>
      'No se pudo acceder a los datos guardados. Inténtalo de nuevo.';

  @override
  String get counterErrorCorruptedData =>
      'No se pudieron leer los datos guardados del contador.';

  @override
  String counterErrorBelowMinimum(int min) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);

    return 'El contador no puede bajar de $minString.';
  }

  @override
  String counterErrorAboveMaximum(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'El contador no puede superar $maxString.';
  }

  @override
  String get loadingSemanticLabel => 'Cargando';

  @override
  String get retryButtonLabel => 'Reintentar';

  @override
  String get notFoundTitle => 'Página no encontrada';

  @override
  String get notFoundMessage => 'La página que buscas no existe.';

  @override
  String get goHomeButtonLabel => 'Ir al inicio';

  @override
  String get startupErrorMessage =>
      'La aplicación no pudo iniciarse. Ciérrala e inténtalo de nuevo.';
}
