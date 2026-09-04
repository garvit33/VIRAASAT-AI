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

    final imagePaths = state.images
        .where(
          (image) =>
              image.storagePath != null,
        )
        .map(
          (image) =>
              image.storagePath!,
        )
        .toList();

    return Product(
      id: productId,

      name:
          state.name.trim(),

      description:
          state.description.trim(),

      artisanStory:
          state.artisanStory.trim(),

      origin:
          state.origin.trim(),

      material:
          state.material.trim(),

      craftTechnique:
          state.craftTechnique.trim(),

      category:
          state.category.trim(),

      language:
          state.selectedLanguage,

      price:
          state.price ?? 0,

      stockQuantity:
          state.stockQuantity,

      hsnCode:
          state.hsnCode.trim(),

      giTagVerified:
          state.giTagVerified,

      giCertificateNumber:
          state.giCertificateNumber.trim(),

      imageUrls:
          imagePaths,

      status: 'draft',
    );
  }
}