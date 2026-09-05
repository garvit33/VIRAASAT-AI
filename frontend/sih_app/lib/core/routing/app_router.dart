import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/product.dart';
import '../../screens/artisan/artisan_dashboard_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/orders/orders_screen.dart';
import '../../screens/products/add_product_screen.dart';
import '../../screens/products/product_publish_screen.dart';
import '../../screens/products/product_review_screen.dart';
import '../../screens/products/products_screen.dart';
import '../../screens/profile/artisan_profile_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/splash/splash_screen.dart';

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    _subscription = Supabase.instance.client.auth.onAuthStateChange.listen(
      (authState) {
        // The first auth event is INITIAL_SESSION.
        // Once received, startup authentication has been resolved.
        if (!_initialized) {
          _initialized = true;
        }

        notifyListeners();
      },
    );
  }

  late final StreamSubscription<AuthState> _subscription;

  bool _initialized = false;

  bool get isInitialized => _initialized;

  bool get isAuthenticated =>
      Supabase.instance.client.auth.currentSession != null;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  AppRouter._();

  static final _authRefreshNotifier = _AuthRefreshNotifier();

  static final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: _authRefreshNotifier,

    redirect: (context, state) {
      final location = state.matchedLocation;

      final isPublicRoute =
          location == '/login' || location == '/signup';

      final isSplash = location == '/splash';

      final isAuthenticated =
          _authRefreshNotifier.isAuthenticated;

      /*
       * Startup:
       *
       * Keep the user on Splash until Supabase has delivered its
       * initial authentication state.
       */
      if (!_authRefreshNotifier.isInitialized) {
        if (isSplash) {
          return null;
        }

        return '/splash';
      }

      /*
       * Authentication has now been resolved.
       *
       * Splash is only a startup screen.
       */
      if (isSplash) {
        return isAuthenticated ? '/artisan' : '/login';
      }

      /*
       * Logged-out users can only access public routes.
       */
      if (!isAuthenticated && !isPublicRoute) {
        return '/login';
      }

      /*
       * Authenticated users should not remain on Login/Signup.
       */
      if (isAuthenticated && isPublicRoute) {
        return '/artisan';
      }

      /*
       * The unified AddProductScreen is used for editing.
       *
       * If somebody attempts to open the edit route without a Product,
       * safely return to Products instead of crashing.
       */
      if (
        location == '/artisan/products/edit' &&
        state.extra is! Product
      ) {
        return '/artisan/products';
      }

      return null;
    },

    routes: [
      // ------------------------------------------------------------
      // SPLASH
      // ------------------------------------------------------------

      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),

      // ------------------------------------------------------------
      // AUTHENTICATED ARTISAN APP
      // ------------------------------------------------------------

      GoRoute(
        path: '/artisan',
        builder: (_, _) => const ArtisanDashboardScreen(),
      ),

      GoRoute(
        path: '/artisan/products',
        builder: (_, _) => const ProductsScreen(),
      ),

      GoRoute(
        path: '/artisan/products/add',
        builder: (_, _) => const AddProductScreen(),
      ),

      GoRoute(
        path: '/artisan/products/edit',
        builder: (_, state) {
          final product = state.extra;

          if (product is! Product) {
            // This should normally be handled by redirect().
            // The fallback prevents a runtime cast crash.
            return const ProductsScreen();
          }

          return AddProductScreen(product: product);
        },
      ),

      GoRoute(
        path: '/artisan/products/publish',
        builder: (_, _) => const ProductPublishScreen(),
      ),

      GoRoute(
        path: '/artisan/products/review',
        builder: (_, _) => const ProductReviewScreen(),
      ),

      GoRoute(
        path: '/artisan/orders',
        builder: (_, _) => const OrdersScreen(),
      ),

      GoRoute(
        path: '/artisan/profile',
        builder: (_, _) => const ArtisanProfileScreen(),
      ),

      GoRoute(
        path: '/artisan/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),

      // ------------------------------------------------------------
      // PUBLIC AUTH ROUTES
      // ------------------------------------------------------------

      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),

      GoRoute(
        path: '/signup',
        builder: (_, _) => const SignupScreen(),
      ),
    ],
  );
}