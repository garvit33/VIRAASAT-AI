import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import 'product_repository.dart';

class SupabaseProductRepository implements ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;

  // ------------------------------------------------------------
  // GET PRODUCTS
  // ------------------------------------------------------------

  @override
  Future<List<Product>> getProducts() async {
    final response = await _client
        .from('products')
        .select('''
          *,
          product_images (
            storage_path
          )
        ''')
        .order(
          'created_at',
          ascending: false,
        );

    return (response as List)
        .map(
          (json) => _productFromDatabase(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  // ------------------------------------------------------------
  // CREATE PRODUCT
  // ------------------------------------------------------------

  @override
  Future<Product> createProduct(
    Product product,
  ) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception(
        'User is not authenticated',
      );
    }

    if (product.id == null) {
      throw Exception(
        'Product ID is required',
      );
    }

    final productData = {
      'id': product.id,
      'artisan_id': user.id,

      'name': product.name,
      'description': product.description,
      'artisan_story': product.artisanStory,

      'origin': product.origin,
      'material': product.material,
      'craft_technique': product.craftTechnique,
      'category': product.category,

      'language': product.language,

      'price': product.price,
      'stock_quantity': product.stockQuantity,

      'hsn_code': product.hsnCode,

      'gi_tag_verified': product.giTagVerified,
      'gi_certificate_number':
          product.giCertificateNumber,

      'status': product.status,
    };

    await _client
        .from('products')
        .insert(productData);

    await _insertProductImages(
      productId: product.id!,
      imageUrls: product.imageUrls,
    );

    return product;
  }

  // ------------------------------------------------------------
  // UPDATE PRODUCT
  // ------------------------------------------------------------

  @override
  Future<Product> updateProduct(
    Product product,
  ) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception(
        'User is not authenticated',
      );
    }

    if (product.id == null) {
      throw Exception(
        'Product ID is required',
      );
    }

    final productData = {
      'name': product.name,
      'description': product.description,
      'artisan_story': product.artisanStory,

      'origin': product.origin,
      'material': product.material,
      'craft_technique': product.craftTechnique,
      'category': product.category,

      'language': product.language,

      'price': product.price,
      'stock_quantity': product.stockQuantity,

      'hsn_code': product.hsnCode,

      'gi_tag_verified': product.giTagVerified,
      'gi_certificate_number':
          product.giCertificateNumber,

      'status': product.status,

      'updated_at':
          DateTime.now().toIso8601String(),
    };

    await _client
        .from('products')
        .update(productData)
        .eq('id', product.id!)
        .eq('artisan_id', user.id);

    // Replace image records with the current list.
    await _client
        .from('product_images')
        .delete()
        .eq(
          'product_id',
          product.id!,
        );

    await _insertProductImages(
      productId: product.id!,
      imageUrls: product.imageUrls,
    );

    return product;
  }

  // ------------------------------------------------------------
  // DELETE PRODUCT
  // ------------------------------------------------------------

  @override
  Future<void> deleteProduct(
    String productId,
  ) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception(
        'User is not authenticated',
      );
    }

    await _client
        .from('products')
        .delete()
        .eq('id', productId)
        .eq('artisan_id', user.id);
  }

  // ------------------------------------------------------------
  // INSERT PRODUCT IMAGES
  // ------------------------------------------------------------

  Future<void> _insertProductImages({
    required String productId,
    required List<String> imageUrls,
  }) async {
    if (imageUrls.isEmpty) {
      return;
    }

    final imageRows =
        <Map<String, dynamic>>[];

    for (int i = 0;
        i < imageUrls.length;
        i++) {
      imageRows.add({
        'product_id': productId,
        'storage_path': imageUrls[i],
        'image_source': 'original',
        'display_order': i,
      });
    }

    await _client
        .from('product_images')
        .insert(imageRows);
  }

  // ------------------------------------------------------------
  // DATABASE → PRODUCT MODEL
  // ------------------------------------------------------------

  Product _productFromDatabase(
    Map<String, dynamic> json,
  ) {
    final images =
        json['product_images'];

    final imageUrls = <String>[];

    if (images is List) {
      for (final image in images) {
        if (image is Map &&
            image['storage_path'] != null) {
          imageUrls.add(
            image['storage_path'].toString(),
          );
        }
      }
    }

    return Product(
      id: json['id']?.toString(),

      name:
          json['name']?.toString() ?? '',

      description:
          json['description']?.toString() ?? '',

      artisanStory:
          json['artisan_story']?.toString() ?? '',

      origin:
          json['origin']?.toString() ?? '',

      material:
          json['material']?.toString() ?? '',

      craftTechnique:
          json['craft_technique']?.toString() ?? '',

      category:
          json['category']?.toString() ?? '',

      language:
          json['language']?.toString() ?? 'Hindi',

      price:
          (json['price'] as num?)
                  ?.toDouble() ??
              0,

      stockQuantity:
          (json['stock_quantity'] as num?)
                  ?.toInt() ??
              0,

      hsnCode:
          json['hsn_code']?.toString() ?? '',

      giTagVerified:
          json['gi_tag_verified']
                  as bool? ??
              false,

      giCertificateNumber:
          json['gi_certificate_number']
                  ?.toString() ??
              '',

      imageUrls: imageUrls,

      status:
          json['status']?.toString() ??
              'draft',
    );
  }
}