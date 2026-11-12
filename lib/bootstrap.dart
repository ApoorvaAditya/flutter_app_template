import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:template/app/startup_error_app.dart';
import 'package:template/core/logging/app_logger.dart';
import 'package:template/infrastructure/logging/console_app_logger.dart';
import 'package:template/di/injection.dart';

/// Composition root. Everything that must happen before the first frame
/// lives here, in order:
///
/// 1. Bind Flutter and install global error handlers.
/// 2. `configureDependencies()` — registers every `@injectable` class and
///    awaits all `@preResolve` setup (Hive init, opening boxes, ...).
///    New async initialisation belongs in an injectable module or a
///    `@PostConstruct(preResolve: true)` method, not here.
/// 3. Run [builder]'s app, or [StartupErrorApp] if step 2 failed.
Future<void> bootstrap(Widget Function() builder) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Usable before DI is ready; replaced by the injected logger afterwards.
  AppLogger logger = ConsoleAppLogger(Logger());

  FlutterError.onError = (details) => logger.error(
    'Flutter framework error',
    error: details.exception,
    stackTrace: details.stack,
  );
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    return true;
  };

  try {
    await configureDependencies();
    logger = getIt<AppLogger>();
  } catch (error, stackTrace) {
    logger.error('Bootstrap failed', error: error, stackTrace: stackTrace);
    runApp(const StartupErrorApp());
    return;
  }

  Bloc.observer = _AppBlocObserver(logger);
  runApp(builder());
}

/// Logs every bloc error so nothing fails silently.
final class _AppBlocObserver extends BlocObserver {
  _AppBlocObserver(this._logger);

  final AppLogger _logger;

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger.error(
      '${bloc.runtimeType} error',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
