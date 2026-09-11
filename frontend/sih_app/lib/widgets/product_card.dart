import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final Future<void> Function(int quantity)? onStockChanged;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onEdit,
    this.onStockChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.imageUrl.isNotEmpty)
              Image.network(
                _imageUrl(product.imageUrl),
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              )
            else
              _placeholder(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          (product.craftTitle ?? product.title).isEmpty
                              ? 'Untitled product'
                              : (product.craftTitle ?? product.title),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _statusChip(product.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.category.isEmpty ? 'Uncategorised' : product.category,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _infoChip(
                        Icons.currency_rupee,
                        '₹${product.priceInr.toStringAsFixed(0)}',
                      ),
                      _infoChip(
                        Icons.inventory_2_outlined,
                        '${product.availableStock} stock',
                      ),
                      if ((product.primaryMaterial ?? '').isNotEmpty)
                        _infoChip(
                          Icons.layers_outlined,
                          product.primaryMaterial!,
                        ),
                      if ((product.craftTechnique ?? '').isNotEmpty)
                        _infoChip(
                          Icons.auto_awesome_outlined,
                          product.craftTechnique!,
                        ),
                    ],
                  ),
                  if (onEdit != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onEdit,
                        child: const Text('Edit'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _imageUrl(String value) {
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    return Supabase.instance.client.storage
        .from('product-images')
        .getPublicUrl(value);
  }

  Widget _statusChip(String status) {
    final label = status.isEmpty ? 'Draft' : status[0].toUpperCase() + status.substring(1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: 150,
      width: double.infinity,
      color: AppColors.primaryLight,
      alignment: Alignment.center,
      child: const Icon(Icons.inventory_2_outlined, size: 42, color: AppColors.primary),
    );
  }
}
