import 'package:supabase_flutter/supabase_flutter.dart';

class ProductImageService {
  ProductImageService._();

  static final SupabaseClient _client =
      Supabase.instance.client;

  static Future<String?> getSignedUrl(
    String storagePath,
  ) async {
    if (storagePath.trim().isEmpty) {
      return null;
    }

    try {
      return await _client.storage
          .from('product-images')
          .createSignedUrl(
            storagePath,
            60 * 60,
          );
    } catch (_) {
      return null;
    }
  }
}