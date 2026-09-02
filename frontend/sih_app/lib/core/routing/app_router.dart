import 'package:go_router/go_router.dart';
import '../../screens/profile/artisan_profile_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/artisan/artisan_dashboard_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';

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
      //profile
      GoRoute(
        path: '/artisan/profile',
        builder: (context, state) =>
            const ArtisanProfileScreen(),
      ),
      //edit profile
      GoRoute(
        path: '/artisan/profile/edit',
        builder: (context, state) =>
            const EditProfileScreen(),
      ),
      // Login
      GoRoute(
        path: '/login',
        builder: (context, state) =>
            const LoginScreen(),
      ),

      // Signup
      GoRoute(
        path: '/signup',
        builder: (context, state) =>
            const SignupScreen(),
      ),
    ],
  );
}