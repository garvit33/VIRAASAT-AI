import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<AppUser?> getCurrentUser() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      return null;
    }

    return AppUser(
      id: user.id,
      name: user.userMetadata?['name'] ?? '',
      email: user.email ?? '',
      role: user.userMetadata?['role'] ?? 'artisan',
      language: user.userMetadata?['language'] ?? 'English',
    );
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;

    if (user == null) {
      throw Exception('Login failed.');
    }

    return AppUser(
      id: user.id,
      name: user.userMetadata?['name'] ?? '',
      email: user.email ?? '',
      role: user.userMetadata?['role'] ?? 'artisan',
      language: user.userMetadata?['language'] ?? 'English',
    );
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String language,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'role': role,
        'language': language,
      },
    );

    final user = response.user;

    if (user == null) {
      throw Exception('Registration failed.');
    }

    return AppUser(
      id: user.id,
      name: name,
      email: email,
      role: role,
      language: language,
    );
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }
}