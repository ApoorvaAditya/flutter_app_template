import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

/// Registers third-party objects that cannot be annotated directly.
///
/// Only raw library objects belong here. Anything the app depends on goes
/// behind an interface with an `@Injectable(as: ...)` implementation instead.
@module
abstract class RegisterModule {
  /// Console logger used by `ConsoleAppLogger`.
  @lazySingleton
  Logger get logger => Logger();
}
