import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/add_product_provider.dart';

class ProductReviewScreen extends ConsumerWidget {
  const ProductReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(addProductProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Product'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStepIndicator(context),
              const SizedBox(height: 24),
              _buildHeader(context, textTheme),
              const SizedBox(height: 24),
              _buildSection(
                context: context,
                title: 'Product Photos',
                child: _buildImages(product),
              ),
              const SizedBox(height: 20),
              _buildSection(
                context: context,
                title: 'Artisan Story',
                child: _buildStory(context, product),
              ),
              const SizedBox(height: 20),
              _buildSection(
                context: context,
                title: 'Product Details',
                child: Column(
                  children: [
                    _buildDetail(
                      context: context,
                      label: 'Product Title',
                      value: product.name,
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Description',
                      value: product.description,
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Material',
                      value: product.material,
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Craft Technique',
                      value: product.craftTechnique,
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Category',
                      value: product.category,
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Origin',
                      value: product.origin,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSection(
                context: context,
                title: 'Pricing & Inventory',
                child: Column(
                  children: [
                    _buildDetail(
                      context: context,
                      label: 'Price',
                      value: product.price == null
                          ? 'Not set'
                          : '₹${product.price!.toStringAsFixed(2)}',
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Market Suggestion',
                      value: product.suggestedPriceRange ?? '',
                    ),
                    _buildDetail(
                      context: context,
                      label: 'Available Stock',
                      value: product.stockQuantity.toString(),
                    ),
                    _buildDetail(
                      context: context,
                      label: 'HSN Tax Code',
                      value: product.hsnCode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSection(
                context: context,
                title: 'GI Tag',
                child: Column(
                  children: [
                    _buildDetail(
                      context: context,
                      label: 'Verified',
                      value: product.giTagVerified ? 'Yes' : 'No',
                    ),
                    if (product.giTagVerified)
                      _buildDetail(
                        context: context,
                        label: 'Certificate Number',
                        value: product.giCertificateNumber,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildContinueButton(context),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Review all details carefully before publishing your craft.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(BuildContext context) {
    return Row(
      children: [
        _buildStep(
          number: '1',
          label: 'Media',
          isCompleted: true,
          isActive: false,
        ),
        _buildLine(),
        _buildStep(
          number: '2',
          label: 'Details',
          isCompleted: true,
          isActive: false,
        ),
        _buildLine(),
        _buildStep(
          number: '3',
          label: 'Review',
          isCompleted: false,
          isActive: true,
        ),
        _buildLine(),
        _buildStep(
          number: '4',
          label: 'Publish',
          isCompleted: false,
          isActive: false,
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
    final active = isCompleted || isActive;

    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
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
                      fontWeight: FontWeight.bold,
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
          style: TextStyle(
            fontSize: 10,
            fontWeight:
                isActive ? FontWeight.bold : FontWeight.w500,
            color: active
                ? AppColors.primary
                : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildLine() {
    return Expanded(
      child: Container(
        height: 1,
        margin: const EdgeInsets.only(
          left: 6,
          right: 6,
          bottom: 20,
        ),
        color: AppColors.border,
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Almost ready!',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Review your craft details before choosing '
          'where to publish it.',
          style: textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildImages(AddProductState product) {
    if (product.images.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade100,
        ),
        child: const Center(
          child: Text('No photos added'),
        ),
      );
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: product.images.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final image = product.images[index];

          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              image.original,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) {
                return Container(
                  width: 120,
                  height: 120,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildStory(
    BuildContext context,
    AddProductState product,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final story = product.artisanStory.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (story.isEmpty)
          Text(
            'No written story added.',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          )
        else
          Text(
            story,
            style: textTheme.bodyMedium,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              Icons.language,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Text(
              product.selectedLanguage,
              style: textTheme.bodySmall,
            ),
          ],
        ),
        if (product.audioStoragePath != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.mic,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Voice recording uploaded',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required Widget child,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildDetail({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final displayValue =
        value.trim().isEmpty ? 'Not provided' : value.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              displayValue,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          context.push('/artisan/products/publish');
        },
        icon: const Icon(
          Icons.arrow_forward_rounded,
        ),
        label: const Text('Continue to Publish'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}