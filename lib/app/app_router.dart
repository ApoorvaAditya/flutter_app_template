import 'package:cupertino_native_better/cupertino_native_better.dart'
    show CNTabBarRouteObserver;
import 'package:go_router/go_router.dart';
import 'package:template/app/not_found_page.dart';
import 'package:template/features/counter/presentation/routes/counter_route.dart';
import 'package:template/features/posts/presentation/routes/posts_route.dart';
import 'package:template/features/settings/presentation/routes/settings_route.dart';

/// Builds the app's router.
///
/// Each feature declares its typed routes (`@TypedGoRoute`) in its own
/// `presentation/routes/` folder; register the generated `$xxxRoute` getter
/// here. Unknown locations (bad deep links, typed web URLs) show
/// [NotFoundPage].
GoRouter createAppRouter({String? initialLocation}) => GoRouter(
  initialLocation: initialLocation ?? const CounterRoute().location,
  routes: [$counterRoute, $settingsRoute, $postsRoute],
  errorBuilder: (_, _) => const NotFoundPage(),
  // Keeps native Liquid Glass views below sheets and dialogs pushed on top.
  observers: [CNTabBarRouteObserver()],
);
