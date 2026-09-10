import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'storage_repository.dart';

class SupabaseStorageRepository
    implements StorageRepository {
  final SupabaseClient _client =
      Supabase.instance.client;

  @override
  Future<String> uploadProductImage({
    required File file,
    required String productId,
  }) async {
    if (!await file.exists()) {
      throw Exception(
        'Product image is no longer available.',
      );
    }

    final extension = _extension(file.path);

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}.$extension';

    final path =
        'private/$productId/$fileName';

    await _client.storage
        .from('product-images')
        .upload(
          path,
          file,
          fileOptions: const FileOptions(
            upsert: false,
          ),
        );

    return path;
  }

  String _extension(String path) {
    final index = path.lastIndexOf('.');

    if (index == -1) {
      return 'jpg';
    }

    final extension =
        path.substring(index + 1).toLowerCase();

    switch (extension) {
      case 'png':
        return 'png';
      case 'webp':
        return 'webp';
      case 'jpeg':
      case 'jpg':
      default:
        return 'jpg';
    }
  }
}