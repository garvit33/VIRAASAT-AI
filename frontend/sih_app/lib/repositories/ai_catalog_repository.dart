import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/generated_listing.dart';
import '../services/ai_catalog_api_service.dart';

class AiCatalogRepository {
  final AiCatalogApiService _service;

  AiCatalogRepository({AiCatalogApiService? service})
    : _service = service ?? AiCatalogApiService();

  Future<GeneratedListing> generateListing({
    required String artisanName,
    required String description,
    required String languageCode,
    required File image,
    File? audio,
  }) {
    return _service.generateListing(
      artisanName: artisanName,
      description: description,
      languageCode: languageCode,
      image: image,
      audio: audio,
    );
  }
}


final aiCatalogRepositoryProvider = Provider<AiCatalogRepository>((ref) {
  return AiCatalogRepository();
});
