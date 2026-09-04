import 'package:go_router/go_router.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/artisan/artisan_dashboard_screen.dart';
import '../../screens/products/product_review_screen.dart';
import '../../screens/profile/artisan_profile_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/products/product_publish_screen.dart';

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

      // Artisan Profile
      GoRoute(
        path: '/artisan/profile',
        builder: (context, state) =>
            const ArtisanProfileScreen(),
      ),

      // Edit Profile
      GoRoute(
        path: '/artisan/profile/edit',
        builder: (context, state) =>
            const EditProfileScreen(),
      ),
      //publish
      GoRoute(
        path: '/artisan/products/publish',
        builder: (context, state) =>
            const ProductPublishScreen(),
      ),

      // Product Review
      GoRoute(
        path: '/artisan/products/review',
        builder: (context, state) =>
            const ProductReviewScreen(),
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