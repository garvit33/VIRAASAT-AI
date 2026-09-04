import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/add_product_provider.dart';

class ProductPublishScreen extends ConsumerWidget {
  const ProductPublishScreen({super.key});

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final product = ref.watch(addProductProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Publish Your Craft',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            16,
            20,
            32,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildStepIndicator(),
              const SizedBox(height: 28),

              Text(
                'Choose where to publish',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Your craft will be published to the '
                'selected marketplace.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 24),

              _buildMarketplaceCard(),

              const SizedBox(height: 16),

              _buildOndcCard(),

              const SizedBox(height: 24),

              _buildProductSummary(
                context,
                product,
              ),

              const SizedBox(height: 24),

              _buildInfoCard(),

              const SizedBox(height: 28),

              _buildPublishButton(
                context,
                ref,
                product,
              ),

              const SizedBox(height: 16),

              Center(
                child: Text(
                  'You can connect additional distribution '
                  'channels in the future.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // STEP INDICATOR
  // ═══════════════════════════════════════════════

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStep(
          number: '1',
          label: 'Media',
          isCompleted: true,
          isActive: false,
        ),
        _buildLine(active: true),
        _buildStep(
          number: '2',
          label: 'Details',
          isCompleted: true,
          isActive: false,
        ),
        _buildLine(active: true),
        _buildStep(
          number: '3',
          label: 'Review',
          isCompleted: true,
          isActive: false,
        ),
        _buildLine(active: true),
        _buildStep(
          number: '4',
          label: 'Publish',
          isCompleted: false,
          isActive: true,
        ),
      ],
    );
  }

  Widget _buildStep({
    required String number,
    required String label,
    required bool isCompleted,
    required bool isActive,
  }) {
    final highlighted =
        isCompleted || isActive;

    return SizedBox(
      width: 54,
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: highlighted
                  ? AppColors.primary
                  : Colors.grey.shade200,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 17,
                      color: Colors.white,
                    )
                  : Text(
                      number,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.bold,
                        color: isActive
                            ? Colors.white
                            : Colors.grey.shade600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isActive
                  ? FontWeight.bold
                  : FontWeight.w500,
              color: highlighted
                  ? AppColors.primary
                  : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLine({
    required bool active,
  }) {
    return Expanded(
      child: Container(
        height: 1,
        margin: const EdgeInsets.only(
          left: 6,
          right: 6,
          bottom: 20,
        ),
        color: active
            ? AppColors.primary
            : AppColors.border,
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // VIRAASAT MARKETPLACE
  // ═══════════════════════════════════════════════

  Widget _buildMarketplaceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary
                  .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.storefront_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Viraasat Marketplace',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.check_circle,
                      size: 22,
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Text(
                  'Required',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your product will be published '
                  'on the Viraasat Marketplace.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // ONDC
  // ═══════════════════════════════════════════════

  Widget _buildOndcCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock_outline,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'ONDC',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            Colors.grey.shade200,
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Coming Soon',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w600,
                          color:
                              Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Publish across participating '
                  'ONDC buyer applications when available.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // PRODUCT SUMMARY
  // ═══════════════════════════════════════════════

  Widget _buildProductSummary(
    BuildContext context,
    AddProductState product,
  ) {
    final textTheme =
        Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Product Summary',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(
            'Product',
            product.name.isEmpty
                ? 'Not provided'
                : product.name,
          ),
          _buildSummaryRow(
            'Category',
            product.category.isEmpty
                ? 'Not provided'
                : product.category,
          ),
          _buildSummaryRow(
            'Price',
            product.price == null
                ? 'Not set'
                : '₹${product.price!.toStringAsFixed(2)}',
          ),
          _buildSummaryRow(
            'Stock',
            product.stockQuantity.toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // INFORMATION
  // ═══════════════════════════════════════════════

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary
            .withValues(alpha: 0.06),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary
              .withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Viraasat Marketplace is required '
              'for every product listing. ONDC integration '
              'will be available as an additional channel '
              'in a future update.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // PUBLISH BUTTON
  // ═══════════════════════════════════════════════

  Widget _buildPublishButton(
    BuildContext context,
    WidgetRef ref,
    AddProductState product,
  ) {
    final isPublishing =
        product.isPublishing;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isPublishing
            ? null
            : () async {
                final success =
                    await ref
                        .read(
                          addProductProvider
                              .notifier,
                        )
                        .publishProduct();

                if (!context.mounted) {
                  return;
                }

                if (success) {
                  ScaffoldMessenger.of(
                    context,
                  )
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Product published successfully!',
                        ),
                      ),
                    );

                  // Give the user a moment to see
                  // the success message before returning.
                  await Future<void>.delayed(
                    const Duration(
                      milliseconds: 700,
                    ),
                  );

                  if (!context.mounted) {
                    return;
                  }

                  context.go('/artisan');
                } else {
                  final error =
                      ref.read(
                    addProductProvider,
                  ).errorMessage;

                  ScaffoldMessenger.of(
                    context,
                  )
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          error ??
                              'Failed to publish product.',
                        ),
                      ),
                    );
                }
              },
        icon: isPublishing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(
                    Colors.white,
                  ),
                ),
              )
            : const Icon(
                Icons.publish_outlined,
              ),
        label: Text(
          isPublishing
              ? 'Publishing...'
              : 'Publish on Viraasat',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              AppColors.primary,
          foregroundColor:
              Colors.white,
          disabledBackgroundColor:
              AppColors.primary
                  .withValues(alpha: 0.6),
          disabledForegroundColor:
              Colors.white,
          padding:
              const EdgeInsets.symmetric(
            vertical: 16,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}