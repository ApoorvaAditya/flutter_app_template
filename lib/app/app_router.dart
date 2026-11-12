import 'package:go_router/go_router.dart';
import 'package:template/app/not_found_page.dart';
import 'package:template/features/counter/presentation/pages/counter_page.dart';

/// Builds the app's router. Each feature contributes its routes here.
GoRouter createAppRouter() => GoRouter(
  initialLocation: CounterPage.path,
  routes: [
    GoRoute(path: CounterPage.path, builder: (_, _) => const CounterPage()),
  ],
  errorBuilder: (_, _) => const NotFoundPage(),
);
