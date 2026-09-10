import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/supabase_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repository = SupabaseAuthRepository();

  ref.onDispose(() {
    repository.dispose();
  });

  return repository;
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
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  bool _initialized = false;

  @override
  AuthState build() {
    Future.microtask(_initialize);

    return const AuthState(
      isLoading: true,
    );
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final repository = ref.read(authRepositoryProvider);

      final user = await repository.getCurrentUser();

      // Don't overwrite a successful login.
      if (state.isAuthenticated) return;

      state = AuthState(
        user: user,
        isAuthenticated: user != null,
        isLoading: false,
      );
    } catch (error) {
      if (state.isAuthenticated) return;

      state = AuthState(
        isLoading: false,
        isAuthenticated: false,
        errorMessage: _cleanError(error),
      );
    }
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
        errorMessage: _cleanError(error),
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
        errorMessage: _cleanError(error),
      );
    }
  }

  Future<void> register({
    required String name,
    required String phone,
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

      final user = await repository.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
        role: role,
        language: language,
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
        errorMessage: _cleanError(error),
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
        errorMessage: _cleanError(error),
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
      await ref.read(authRepositoryProvider).logout();

      state = const AuthState();
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _cleanError(error),
      );

      rethrow;
    }
  }

  String _cleanError(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return message;
  }
}