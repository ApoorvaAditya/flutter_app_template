import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

/// Registers third-party objects that cannot be annotated directly.
@module
abstract class RegisterModule {
  /// Hive, initialised once before any box is opened.
  @preResolve
  @singleton
  Future<HiveInterface> hive() async {
    await Hive.initFlutter();
    return Hive;
  }

  /// Console logger used by `ConsoleAppLogger`.
  @lazySingleton
  Logger get logger => Logger();
}
