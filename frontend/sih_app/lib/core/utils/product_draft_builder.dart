import '../../models/product.dart';
import '../../providers/add_product_provider.dart';

class ProductDraftBuilder {
  ProductDraftBuilder._();

  static Product fromState(
    AddProductState state,
  ) {
    final productId =
        state.productId;

    if (productId == null) {
      throw Exception(
        'Product ID has not been generated yet.',
      );
    }

    return Product(
      id: productId,
      craftTitle: state.name.trim(),
      craftStory: state.description.trim(),
      localDescription: state.localDescription,
      primaryMaterial: state.material.trim(),
      secondaryMaterials: state.secondaryMaterials,
      craftTechnique: state.craftTechnique.trim(),
      category: state.category.trim(),
      priceInr: state.price ?? 0,
      availableStock: state.stockQuantity,
      artisanLocation: state.origin.trim().isEmpty ? null : state.origin.trim(),
      tags: state.tags,
      transcript: state.transcript,
      translatedInput: state.translatedInput,
      aiProvider: state.aiProvider,
      aiConfidence: state.aiConfidence,
      aiWarnings: state.aiWarnings,
      status: 'draft',
    );
  }
}