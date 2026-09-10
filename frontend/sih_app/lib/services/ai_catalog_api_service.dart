import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image/image.dart' as img;

import '../repositories/supabase_auth_repository.dart';
import '../core/network/api_config.dart';
import '../models/generated_listing.dart';

class AiCatalogApiService {
  final http.Client _client;

  AiCatalogApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<GeneratedListing> generateListing({
    required String artisanName,
    required String description,
    required String languageCode,
    required File image,
    File? audio,
  }) async {
    if (!await image.exists()) {
      throw const AiCatalogException(
        'The selected image is no longer available.',
      );
    }

    // Convert any picked image format to JPEG.
    final originalBytes = await image.readAsBytes();
    final decodedImage = img.decodeImage(originalBytes);

    if (decodedImage == null) {
      throw const AiCatalogException(
        'Unable to read the selected image.',
      );
    }

    final jpegBytes = img.encodeJpg(
      decodedImage,
      quality: 90,
    );

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.baseUrl}/api/seller/snaplist/generate',
      ),
    )
      ..fields['artisan_name'] = artisanName
      ..fields['description'] = description
      ..fields['language_code'] = languageCode
      ..fields['provider'] = 'ollama';

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        jpegBytes,
        filename: 'product.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    if (audio != null) {
      if (!await audio.exists()) {
        throw const AiCatalogException(
          'The selected audio is no longer available.',
        );
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          audio.path,
          filename: 'voice_description.wav',
          contentType: MediaType('audio', 'wav'),
        ),
      );
    }

    final accessToken =
        await SupabaseAuthRepository().getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw const AiCatalogException(
        'Please login again before using AI generation.',
      );
    }

    request.headers['Authorization'] =
        'Bearer $accessToken';

    try {
      final response = await _client
          .send(request)
          .timeout(const Duration(seconds: 90));

      final body =
          await response.stream.bytesToString();

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw AiCatalogException(
          _messageForStatus(
            response.statusCode,
            body,
          ),
        );
      }

      final decoded = jsonDecode(body);

      if (decoded is! Map<String, dynamic>) {
        throw const AiCatalogException(
          'The AI response was not in the expected format.',
        );
      }

      return GeneratedListing.fromJson(decoded);
    } on AiCatalogException {
      rethrow;
    } on SocketException {
      throw const AiCatalogException(
        'Unable to connect to Viraasat AI. Check your internet connection.',
      );
    } on TimeoutException {
      throw const AiCatalogException(
        'AI generation took too long. Please try again.',
      );
    } on FormatException {
      throw const AiCatalogException(
        'The AI response could not be read. Please try again.',
      );
    } catch (_) {
      throw const AiCatalogException(
        'AI generation failed. Please try again.',
      );
    }
  }

  String _messageForStatus(
    int statusCode,
    String body,
  ) {
    if (statusCode >= 500) {
      return 'Viraasat AI is temporarily unavailable.';
    }

    if (statusCode >= 400) {
      return 'HTTP $statusCode: $body';
    }

    return body.isEmpty
        ? 'AI generation failed.'
        : body;
  }
}

class AiCatalogException implements Exception {
  final String message;

  const AiCatalogException(this.message);

  @override
  String toString() => message;
}