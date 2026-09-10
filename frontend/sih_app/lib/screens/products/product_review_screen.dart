import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/add_product_provider.dart';

class ProductReviewScreen extends ConsumerWidget {
  const ProductReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addProductProvider);
    final rows = <String, String>{
      'Product title': state.name,
      'Description': state.description,
      'Primary material': state.material,
      'Craft technique': state.craftTechnique,
      'Category': state.category,
      'Artisan location': state.origin,
      'Price': state.price == null ? '' : '₹${state.price!.toStringAsFixed(0)}',
      'Available stock': '${state.stockQuantity}',
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Review Product')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Text(
              'Final review',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Check your AI-generated listing before publishing.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 18),
            if (state.image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  state.image!.original,
                  height: 230,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            ...rows.entries.map(
              (entry) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(entry.key),
                  subtitle: Text(
                    entry.value.isEmpty ? 'Not provided' : entry.value,
                  ),
                ),
              ),
            ),
            if (state.aiWarnings.isNotEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_rounded),
                  title: const Text('AI warnings'),
                  subtitle: Text(state.aiWarnings.join('\n')),
                ),
              ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => context.push('/artisan/products/publish'),
              child: const Text('Continue to Publish'),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Back to Edit'),
            ),
          ],
        ),
      ),
    );
  }
}
