import '../models/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts();

  Future<Product> createProduct(Product product);

  Future<Product> updateProduct(Product product);

  Future<void> deleteProduct(String productId);
}

class LocalProductRepository implements ProductRepository {
  final List<Product> _products = [];

  @override
  Future<List<Product>> getProducts() async {
    return List.unmodifiable(_products);
  }

  @override
  Future<Product> createProduct(Product product) async {
    final newProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: product.name,
      description: product.description,
      region: product.region,
      language: product.language,
      price: product.price,
      imageUrl: product.imageUrl,
    );

    _products.add(newProduct);

    return newProduct;
  }

  @override
  Future<Product> updateProduct(Product product) async {
    final index = _products.indexWhere(
      (item) => item.id == product.id,
    );

    if (index == -1) {
      throw Exception('Product not found');
    }

    _products[index] = product;

    return product;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere(
      (product) => product.id == productId,
    );
  }
}