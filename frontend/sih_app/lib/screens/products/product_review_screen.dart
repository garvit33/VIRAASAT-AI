import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (state.image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(state.image!.original, height: 220, fit: BoxFit.cover),
            ),
          const SizedBox(height: 20),
          ...rows.entries.map(
            (entry) => ListTile(
              title: Text(entry.key),
              subtitle: Text(entry.value.isEmpty ? 'Not provided' : entry.value),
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
        ],
      ),
    );
  }
}
