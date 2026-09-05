import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/supabase_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository();
});

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthState {
  final AppUser? user;
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AppUser? user,
    bool clearUser = false,
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated:
          isAuthenticated ?? this.isAuthenticated,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final repository = ref.read(authRepositoryProvider);

    final subscription = repository.authStateChanges.listen(
      (user) {
        /*
         * Supabase authentication is the source of truth.
         *
         * Whenever the session changes:
         *   signed in  → user != null
         *   signed out → user == null
         *
         * Keep Riverpod synchronized with that state.
         */
        state = AuthState(
          user: user,
          isAuthenticated: user != null,
          isLoading: false,
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          errorMessage: error.toString(),
        );
      },
    );

    ref.onDispose(subscription.cancel);

    /*
     * The actual authentication state will be supplied by
     * Supabase's authStateChanges stream.
     *
     * Starting in loading prevents consumers from treating
     * startup as an authenticated or logged-out state before
     * Supabase has resolved the session.
     */
    return const AuthState(
      isLoading: true,
    );
  }

  Future<void> checkAuthentication() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final repository = ref.read(authRepositoryProvider);

      final user = await repository.getCurrentUser();

      state = AuthState(
        user: user,
        isAuthenticated: user != null,
        isLoading: false,
      );
    } catch (error) {
      state = AuthState(
        isLoading: false,
        isAuthenticated: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final repository = ref.read(authRepositoryProvider);

      /*
       * Supabase will emit the authentication event after
       * successful sign-in. The listener above keeps the
       * provider synchronized.
       */
      final user = await repository.login(
        email: email,
        password: password,
      );

      state = AuthState(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } catch (error) {
      state = AuthState(
        isLoading: false,
        isAuthenticated: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String language,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final repository = ref.read(authRepositoryProvider);

      await repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
        language: language,
      );

      /*
       * Keep the existing behavior:
       *
       * Signup does not force an authenticated application state.
       * Supabase remains the source of truth.
       */
      state = const AuthState(
        isLoading: false,
        isAuthenticated: false,
      );
    } catch (error) {
      state = AuthState(
        isLoading: false,
        isAuthenticated: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> updateProfile({
    required String name,
    required String craft,
    required String origin,
    required String bio,
    required String language,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final repository = ref.read(authRepositoryProvider);

      final user = await repository.updateProfile(
        name: name,
        craft: craft,
        origin: origin,
        bio: bio,
        language: language,
      );

      state = AuthState(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );

      rethrow;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      /*
       * Supabase signOut() is the actual source of truth.
       *
       * authStateChanges will subsequently emit the signed-out
       * state and synchronize this provider.
       */
      await ref.read(authRepositoryProvider).logout();

      state = const AuthState();
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );

      rethrow;
    }
  }
}