import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Stream<AppUser?> get authStateChanges => _client.auth.onAuthStateChange.map(
    (event) => event.session == null ? null : _mapUser(event.session!.user),
  );

  AppUser _mapUser(User user) {
    final metadata = user.userMetadata ?? {};

    return AppUser(
      id: user.id,
      name: metadata['name']?.toString() ?? '',
      email: user.email ?? '',
      role: metadata['role']?.toString() ?? 'artisan',
      language: metadata['language']?.toString() ?? 'English',
      craft: metadata['craft']?.toString() ?? '',
      origin: metadata['origin']?.toString() ?? '',
      bio: metadata['bio']?.toString() ?? '',
      profileImageUrl: metadata['profile_image_url']?.toString(),
    );
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      return null;
    }

    return _mapUser(user);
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

    return _mapUser(user);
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
        'craft': '',
        'origin': '',
        'bio': '',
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
  Future<AppUser> updateProfile({
    required String name,
    required String craft,
    required String origin,
    required String bio,
    required String language,
  }) async {
    final currentUser = _client.auth.currentUser;

    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }

    final response = await _client.auth.updateUser(
      UserAttributes(
        data: {
          ...?currentUser.userMetadata,
          'name': name,
          'craft': craft,
          'origin': origin,
          'bio': bio,
          'language': language,
        },
      ),
    );

    final user = response.user;

    if (user == null) {
      throw Exception('Profile update failed.');
    }

    return _mapUser(user);
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }
}
