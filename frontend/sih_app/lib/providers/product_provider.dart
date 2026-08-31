import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

final productRepositoryProvider =
    Provider<ProductRepository>((ref) {
  throw UnimplementedError(
    'ProductRepository has not been configured.',
  );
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

  Future<void> addProduct(Product product) async {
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
    } catch (error, stackTrace) {
      state = AsyncError(
        error,
        stackTrace,
      );
    }
  }

  Future<void> deleteProduct(
    String productId,
  ) async {
    final repository =
        ref.read(productRepositoryProvider);

    try {
      await repository.deleteProduct(productId);

      final currentProducts =
          state.value ?? [];

      state = AsyncData(
        currentProducts
            .where(
              (product) => product.id != productId,
            )
            .toList(),
      );
    } catch (error, stackTrace) {
      state = AsyncError(
        error,
        stackTrace,
      );
    }
  }
}