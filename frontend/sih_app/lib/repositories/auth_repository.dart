import '../models/user.dart';

abstract class AuthRepository {
  Stream<AppUser?> get authStateChanges;

  Future<AppUser?> getCurrentUser();

  Future<AppUser> login({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String role,
    required String language,
  });

  Future<AppUser> updateProfile({
    required String name,
    required String craft,
    required String origin,
    required String bio,
    required String language,
  });

  Future<void> logout();
}