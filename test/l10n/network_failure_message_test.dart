import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template/l10n/l10n.dart';
import 'package:template/l10n/network_failure_message.dart';

void main() {
  const failures = <NetworkFailure>[
    NetworkFailure.noConnection(),
    NetworkFailure.timeout(),
    NetworkFailure.unauthorized(),
    NetworkFailure.forbidden(),
    NetworkFailure.notFound(),
    NetworkFailure.clientError(422),
    NetworkFailure.serverError(500),
    NetworkFailure.badResponse(),
    NetworkFailure.cancelled(),
    NetworkFailure.badCertificate(),
    NetworkFailure.unexpected(),
  ];

  for (final locale in AppLocalizations.supportedLocales) {
    test('every failure has a distinct message in $locale', () async {
      final l10n = await AppLocalizations.delegate.load(locale);
      final messages = failures.map((f) => f.message(l10n)).toList();
      expect(messages, everyElement(isNotEmpty));
      expect(messages.toSet(), hasLength(failures.length));
    });
  }

  test('supportedLocales is not empty', () {
    expect(AppLocalizations.supportedLocales, isNot(isEmpty));
    expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
  });
}
