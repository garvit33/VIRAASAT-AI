import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/supabase_auth_repository.dart';

final authRepositoryProvider =
    Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository();
});

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(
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
          clearError
              ? null
              : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState();
  }

  Future<void> checkAuthentication() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final repository =
          ref.read(authRepositoryProvider);

      final user =
          await repository.getCurrentUser();

      state = state.copyWith(
        user: user,
        isAuthenticated: user != null,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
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
      final repository =
          ref.read(authRepositoryProvider);

      final user = await repository.login(
        email: email,
        password: password,
      );

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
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
      final repository =
          ref.read(authRepositoryProvider);

      await repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
        language: language,
      );

      state = state.copyWith(
        clearUser: true,
        isAuthenticated: false,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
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
      final repository =
          ref.read(authRepositoryProvider);

      final user =
          await repository.updateProfile(
        name: name,
        craft: craft,
        origin: origin,
        bio: bio,
        language: language,
      );

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        clearError: true,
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
    final repository =
        ref.read(authRepositoryProvider);

    await repository.logout();

    state = const AuthState();
  }
}