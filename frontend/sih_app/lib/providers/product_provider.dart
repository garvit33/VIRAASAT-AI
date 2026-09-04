import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../repositories/supabase_product_repository.dart';

final productRepositoryProvider =
    Provider<ProductRepository>((ref) {
  return SupabaseProductRepository();
});

final productsProvider =
    AsyncNotifierProvider<ProductsNotifier, List<Product>>(
  ProductsNotifier.new,
);

class ProductsNotifier
    extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final repository =
        ref.read(productRepositoryProvider);

    return repository.getProducts();
  }

  // ------------------------------------------------------------
  // ADD PRODUCT
  // ------------------------------------------------------------

  Future<Product> addProduct(
    Product product,
  ) async {
    final repository =
        ref.read(productRepositoryProvider);

    try {
      final createdProduct =
          await repository.createProduct(product);

      final currentProducts =
          state.value ?? [];

      state = AsyncData([
        ...currentProducts,
        createdProduct,
      ]);

      return createdProduct;
    } catch (error, stackTrace) {
      state = AsyncError(
        error,
        stackTrace,
      );

      rethrow;
    }
  }

  // ------------------------------------------------------------
  // UPDATE PRODUCT
  // ------------------------------------------------------------

  Future<Product> updateProduct(
    Product product,
  ) async {
    final repository =
        ref.read(productRepositoryProvider);

    try {
      final updatedProduct =
          await repository.updateProduct(product);

      final currentProducts =
          state.value ?? [];

      state = AsyncData(
        currentProducts.map((existingProduct) {
          if (existingProduct.id ==
              updatedProduct.id) {
            return updatedProduct;
          }

          return existingProduct;
        }).toList(),
      );

      return updatedProduct;
    } catch (error, stackTrace) {
      state = AsyncError(
        error,
        stackTrace,
      );

      rethrow;
    }
  }

  // ------------------------------------------------------------
  // DELETE PRODUCT
  // ------------------------------------------------------------

  Future<void> deleteProduct(
    String productId,
  ) async {
    final repository =
        ref.read(productRepositoryProvider);

    try {
      await repository.deleteProduct(
        productId,
      );

      final currentProducts =
          state.value ?? [];

      state = AsyncData(
        currentProducts
            .where(
              (product) =>
                  product.id != productId,
            )
            .toList(),
      );
    } catch (error, stackTrace) {
      state = AsyncError(
        error,
        stackTrace,
      );

      rethrow;
    }
  }

  // ------------------------------------------------------------
  // REFRESH PRODUCTS
  // ------------------------------------------------------------

  Future<void> refreshProducts() async {
    state = const AsyncLoading();

    try {
      final repository =
          ref.read(productRepositoryProvider);

      final products =
          await repository.getProducts();

      state = AsyncData(products);
    } catch (error, stackTrace) {
      state = AsyncError(
        error,
        stackTrace,
      );
    }
  }
}