import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../models/product.dart';
import '../../repositories/supabase_auth_repository.dart';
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
    final repository = SupabaseAuthRepository();
    _repository = repository;
    _subscription = repository.authStateChanges.listen((_) {
      _initialized = true;
      notifyListeners();
    });
    _initialize(repository);
  }

  late final SupabaseAuthRepository _repository;
  late final StreamSubscription _subscription;

  bool _initialized = false;
  bool _authenticated = false;

  bool get isInitialized => _initialized;
  bool get isAuthenticated => _authenticated;

  Future<void> _initialize(SupabaseAuthRepository repository) async {
    final user = await repository.getCurrentUser();
    _authenticated = user != null;
    _initialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    _repository.dispose();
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

      if (!_authRefreshNotifier.isInitialized) {
        return isSplash ? null : '/splash';
      }

      if (isSplash) {
        return _authRefreshNotifier.isAuthenticated
            ? '/artisan'
            : '/login';
      }

      if (!_authRefreshNotifier.isAuthenticated && !isPublicRoute) {
        return '/login';
      }

      if (_authRefreshNotifier.isAuthenticated && isPublicRoute) {
        return '/artisan';
      }

      if (location == '/artisan/products/edit' &&
          state.extra is! Product) {
        return '/artisan/products';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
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
          return product is Product
              ? AddProductScreen(product: product)
              : const ProductsScreen();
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
