import '../../models/product.dart';
import '../../providers/add_product_provider.dart';

class ProductDraftBuilder {
  ProductDraftBuilder._();

  static Product fromState(
    AddProductState state, {
    required String artisanId,
    required String artisanName,
    required String imageUrl,
  }) {
    final productId = state.productId;

    if (productId == null || productId.isEmpty) {
      throw Exception('Product ID has not been generated yet.');
    }

    final primaryMaterial = state.material.trim();
    final secondaryMaterials = state.secondaryMaterials
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final materials = <String>[
      if (primaryMaterial.isNotEmpty) primaryMaterial,
      ...secondaryMaterials,
    ];

    return Product(
      id: productId,
      artisanId: artisanId.trim(),
      artisanName: artisanName.trim(),
      title: state.name.trim(),
      description: state.description.trim(),
      category: state.category.trim(),
      materials: materials,
      priceInr: state.price?.round() ?? 0,
      imageUrl: imageUrl,
      audioUrl: null,
      status: 'draft',
      localDescription:
          state.localDescription?.trim().isNotEmpty == true
              ? state.localDescription!.trim()
              : state.description.trim(),
      sourceLanguageCode: _languageCode(state.selectedLanguage),
      craftTitle: state.name.trim().isEmpty ? null : state.name.trim(),
      craftStory:
          state.description.trim().isEmpty ? null : state.description.trim(),
      primaryMaterial:
          primaryMaterial.isEmpty ? null : primaryMaterial,
      secondaryMaterials: secondaryMaterials,
      craftTechnique:
          state.craftTechnique.trim().isEmpty
              ? null
              : state.craftTechnique.trim(),
      hsnTaxCode: null,
      marketPriceMin: _parseMin(state.suggestedPriceRange),
      marketPriceMax: _parseMax(state.suggestedPriceRange),
      availableStock: state.stockQuantity,
      artisanLocation:
          state.origin.trim().isEmpty ? null : state.origin.trim(),
      tags: state.tags,
      transcript: state.transcript,
      translatedInput: state.translatedInput,
      aiProvider: state.aiProvider,
      aiConfidence: state.aiConfidence,
      aiWarnings: state.aiWarnings,
    );
  }

  static int? _parseMin(String? value) {
    if (value == null) return null;
    final matches = RegExp(r'\d+').allMatches(value).toList();
    return matches.isEmpty ? null : int.tryParse(matches.first.group(0)!);
  }

  static int? _parseMax(String? value) {
    if (value == null) return null;
    final matches = RegExp(r'\d+').allMatches(value).toList();
    return matches.length < 2 ? null : int.tryParse(matches[1].group(0)!);
  }

  static String _languageCode(String language) {
    const codes = {
      'Hindi': 'hi',
      'English': 'en',
      'Bengali': 'bn',
      'Gujarati': 'gu',
      'Marathi': 'mr',
      'Tamil': 'ta',
      'Telugu': 'te',
      'Kannada': 'kn',
      'Punjabi': 'pa',
      'Rajasthani': 'raj',
    };
    return codes[language] ?? 'unknown';
  }
}
