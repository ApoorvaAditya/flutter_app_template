import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:template/di/injection.config.dart';

/// Global service locator. Only the composition root (bootstrap, pages that
/// create blocs) should read from it; everything else gets constructor
/// injection.
final GetIt getIt = GetIt.instance;

/// Registers every `@injectable` class and awaits all `@preResolve`
/// initialisation (e.g. opening storage) before returning.
@InjectableInit()
Future<void> configureDependencies() async {
  await getIt.init();
}
