import 'dart:io';

abstract class StorageRepository {
  Future<String> uploadProductImage({
    required File file,
    required String userId,
  });

  Future<String> uploadAudio({
    required File file,
    required String userId,
  });
}