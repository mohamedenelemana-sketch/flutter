import 'package:go_router/go_router.dart';

import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/pages/home_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import 'app_routes.dart';
import 'stream_listenable.dart';

GoRouter createRouter(WatchAuthState watchAuthState) {
  const authRoutes = {AppRoutes.login, AppRoutes.register};

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: StreamListenable(watchAuthState()),
    redirect: (context, state) {
      final signedIn = watchAuthState.currentUser != null;
      final onAuthRoute = authRoutes.contains(state.matchedLocation);
      if (!signedIn && !onAuthRoute) return AppRoutes.login;
      if (signedIn && onAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
    ],
  );
}
