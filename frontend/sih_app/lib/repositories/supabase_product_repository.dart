import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import 'product_repository.dart';

class SupabaseProductRepository implements ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<Product>> getProducts() async {
    final response = await _client
        .from('products')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map(
          (json) => Product.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  @override
  Future<List<Product>> getProductsForAccount(
    String accountId,
  ) async {
    final artisan = await _client
        .from('artisans')
        .select('id')
        .eq('account_id', accountId)
        .maybeSingle();

    if (artisan == null) {
      return [];
    }

    final response = await _client
        .from('products')
        .select()
        .eq('artisan_id', artisan['id'].toString())
        .order('created_at', ascending: false);

    return (response as List)
        .map(
          (json) => Product.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  Future<String> getArtisanIdFromAccountId(
    String accountId,
  ) async {
    final response = await _client
        .from('artisans')
        .select('id')
        .eq('account_id', accountId)
        .maybeSingle();

    if (response == null) {
      throw Exception(
        'Artisan profile not found for this account.',
      );
    }

    return response['id'] as String;
  }

  @override
  Future<Product> createProduct(
    Product product,
  ) async {
    final data = product.toJson();

    // Keep both IDs:
    // - id must match the ID used for the image storage path.
    // - artisan_id must reference artisans.id.
    await _client
        .from('products')
        .insert(data);

    return product;
  }

  @override
  Future<Product> updateProduct(
    Product product,
  ) async {
    if (product.id == null) {
      throw Exception('Product ID is required.');
    }

    final data = product.toJson();

    data.remove('id');
    data.remove('artisan_id');

    data['updated_at'] =
        DateTime.now().toIso8601String();

    final response = await _client
        .from('products')
        .update(data)
        .eq('id', product.id!)
        .select()
        .single();

    return Product.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  @override
  Future<void> deleteProduct(
    String productId,
  ) async {
    await _client
        .from('products')
        .delete()
        .eq('id', productId);
  }
}
