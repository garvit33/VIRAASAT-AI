import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/user.dart';
import 'auth_repository.dart';
import '../core/network/api_config.dart';

class SupabaseAuthRepository implements AuthRepository {
  static const String _baseUrl = ApiConfig.baseUrl;

  static const String _tokenKey = 'app_session_token';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  final StreamController<AppUser?> _authController =
      StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> get authStateChanges =>
      _authController.stream;

  Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json',
      };

  Future<Map<String, dynamic>> _handleResponse(
    http.Response response,
  ) async {
    dynamic decoded;

    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    }

    String message = 'Request failed';

    if (decoded is Map<String, dynamic>) {
      final detail = decoded['detail'];

      if (detail is String) {
        message = detail;
      } else if (detail != null) {
        message = detail.toString();
      }
    } else if (decoded != null) {
      message = decoded.toString();
    }

    throw Exception(message);
  }

  AppUser _mapAccount(Map<String, dynamic> account) {
    return AppUser(
      id: account['id']?.toString() ?? '',
      name: account['display_name']?.toString() ?? '',
      email: account['email']?.toString() ?? '',
      role: account['role']?.toString() ?? '',
      language: 'English',
    );
  }

  Future<void> _saveToken(String token) async {
    await _storage.write(
      key: _tokenKey,
      value: token,
    );
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> _clearToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getAccessToken();

    if (token == null || token.isEmpty) {
      return {};
    }

    return {
      'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final token = await getAccessToken();

    if (token == null || token.isEmpty) {
      _authController.add(null);
      return null;
    }

    try {
      final response = await http
    .get(
      Uri.parse('$_baseUrl/api/auth/me'),
      headers: {
        ..._jsonHeaders,
        'Authorization': 'Bearer $token',
      },
    )
    .timeout(
      const Duration(seconds: 15),
    );

      final data = await _handleResponse(response);

      final account = data['account'];

      if (account is! Map<String, dynamic>) {
        await _clearToken();
        _authController.add(null);
        return null;
      }

      final user = _mapAccount(account);

      _authController.add(user);

      return user;
    } catch (_) {
      await _clearToken();
      _authController.add(null);
      return null;
    }
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/login'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'role': 'seller',
        'identifier': email.trim(),
        'password': password,
      }),
    );

    final data = await _handleResponse(response);

    final token = data['access_token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Login succeeded but no session token was returned.');
    }

    await _saveToken(token);

    final account = data['account'];

    if (account is! Map<String, dynamic>) {
      throw Exception('Login succeeded but account data was missing.');
    }

    final user = _mapAccount(account);

    _authController.add(user);

    return user;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String role,
    required String language,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/signup'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'role': 'seller',
        'display_name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim().isEmpty ? null : email.trim(),
        'password': password,
      }),
    );

    final data = await _handleResponse(response);
    final token = data['access_token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Signup succeeded but no session token was returned.');
    }

    await _saveToken(token);

    final account = data['account'];
    if (account is! Map<String, dynamic>) {
      throw Exception('Signup succeeded but account data was missing.');
    }

    final user = _mapAccount(account);
    _authController.add(user);
    return user;
  }

  @override
  Future<AppUser> updateProfile({
    required String name,
    required String craft,
    required String origin,
    required String bio,
    required String language,
  }) async {
    final headers = await _authHeaders();

    if (!headers.containsKey('Authorization')) {
      throw Exception('You are not authenticated.');
    }

    final response = await http.patch(
      Uri.parse('$_baseUrl/api/seller/profile'),
      headers: {
        ..._jsonHeaders,
        ...headers,
      },
      body: jsonEncode({
        'artisan_name': name,
        'craft_type': craft,
        'location': origin,
        'preferred_language': _languageCode(language),
      }),
    );

    final data = await _handleResponse(response);

    final account = await _accountFromCurrentSession();

    return AppUser(
      id: account.id,
      name: data['artisan_name']?.toString() ?? name,
      email: account.email,
      role: account.role,
      language: language,
      craft: data['craft_type']?.toString() ?? craft,
      origin: data['location']?.toString() ?? origin,
      bio: bio,
    );
  }

  Future<AppUser> _accountFromCurrentSession() async {
    final token = await getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session.');
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/api/auth/me'),
      headers: {
        ..._jsonHeaders,
        'Authorization': 'Bearer $token',
      },
    );

    final data = await _handleResponse(response);

    final account = data['account'];

    if (account is! Map<String, dynamic>) {
      throw Exception('Account information not found.');
    }

    return _mapAccount(account);
  }

  String _languageCode(String language) {
    switch (language.toLowerCase()) {
      case 'hindi':
        return 'hi';
      case 'gujarati':
        return 'gu';
      case 'marathi':
        return 'mr';
      case 'tamil':
        return 'ta';
      case 'telugu':
        return 'te';
      case 'kannada':
        return 'kn';
      case 'bengali':
        return 'bn';
      case 'punjabi':
        return 'pa';
      default:
        return 'en';
    }
  }

  @override
  Future<void> logout() async {
    final token = await getAccessToken();

    try {
      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse('$_baseUrl/api/auth/logout'),
          headers: {
            ..._jsonHeaders,
            'Authorization': 'Bearer $token',
          },
        );
      }
    } finally {
      await _clearToken();
      _authController.add(null);
    }
  }

  void dispose() {
    _authController.close();
  }
}