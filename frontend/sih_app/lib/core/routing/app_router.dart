import 'package:go_router/go_router.dart';

import '../../screens/splash/splash_screen.dart';
import '../../screens/artisan/artisan_dashboard_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',

    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        builder: (context, state) =>
            const SplashScreen(),
      ),

      // Artisan Dashboard
      GoRoute(
        path: '/artisan',
        builder: (context, state) =>
            const ArtisanDashboardScreen(),
      ),
    ],
  );
}