import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'storage_repository.dart';

class SupabaseStorageRepository implements StorageRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<String> uploadProductImage({
    required File file,
    required String productId,
  }) async {
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}.jpg';

    final path =
        'private/$productId/$fileName';

    await _client.storage
        .from('product-images')
        .upload(path, file);

    return path;
  }

  @override
  Future<String> uploadAudio({
    required File file,
    required String productId,
  }) async {
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}.m4a';

    final path =
        'private/$productId/$fileName';

    await _client.storage
        .from('audio')
        .upload(path, file);

    return path;
  }
}