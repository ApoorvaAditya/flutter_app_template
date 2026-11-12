import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/infrastructure/logging/console_app_logger.dart';

class _MockLogger extends Mock implements Logger;

void main() {
  test('forwards each level to the logger package', () {
    final logger = _MockLogger();
    final error = StateError('x');
    ConsoleAppLogger(logger)
      ..debug('d')
      ..info('i')
      ..warning('w', error: error, stackTrace: StackTrace.empty)
      ..error('e', error: error, stackTrace: StackTrace.empty);

    verify(() => logger.d('d')).called(1);
    verify(() => logger.i('i')).called(1);
    verify(() => logger.w('w', error: error, stackTrace: StackTrace.empty))
        .called(1);
    verify(() => logger.e('e', error: error, stackTrace: StackTrace.empty))
        .called(1);
  });
}
