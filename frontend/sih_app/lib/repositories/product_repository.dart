import '../models/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts();

  Future<List<Product>> getProductsForAccount(String accountId);

  Future<Product> createProduct(
    Product product,
  );

  Future<Product> updateProduct(
    Product product,
  );

  Future<void> deleteProduct(
    String productId,
  );
}