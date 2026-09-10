import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/product.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_button.dart';

class ArtisanDashboardScreen extends ConsumerWidget {
  const ArtisanDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final productsState = ref.watch(productsProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viraasat AI'),
        actions: [
          IconButton(
            tooltip: 'My profile',
            onPressed: () => context.push('/artisan/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(productsProvider.notifier).refreshProducts(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _ProfileSnapshot(user: user),
            const SizedBox(height: 24),
            AppButton(
              label: 'Add Product',
              icon: Icons.add_circle_outline,
              onPressed: () => context.push('/artisan/products/add'),
            ),
            const SizedBox(height: 28),
            const Text('Your catalogue', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 12),
            productsState.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => _SectionError(
                message: 'Unable to load product statistics.',
                onRetry: () =>
                    ref.read(productsProvider.notifier).refreshProducts(),
              ),
              data: (products) => _DashboardData(products: products),
            ),
            const SizedBox(height: 28),
            if (_needsProfileCompletion(user)) ...[
              const _ProfileCompletion(),
              const SizedBox(height: 28),
            ],
            const Text('Quick actions', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 12),
            _QuickActions(),
          ],
        ),
      ),
    );
  }

  bool _needsProfileCompletion(AppUser? user) {
    return user == null ||
        user.name.trim().isEmpty ||
        user.craft.trim().isEmpty ||
        user.origin.trim().isEmpty ||
        user.bio.trim().isEmpty;
  }
}

class _ProfileSnapshot extends StatelessWidget {
  final AppUser? user;

  const _ProfileSnapshot({required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user?.name.trim().isNotEmpty == true ? user!.name : 'Artisan';
    final details = [
      if (user?.craft.trim().isNotEmpty == true) user!.craft,
      if (user?.origin.trim().isNotEmpty == true) user!.origin,
    ].join(' • ');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _Avatar(user: user, radius: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Namaste, $name', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 4),
                Text(
                  details.isEmpty
                      ? 'Complete your artisan profile to tell your story.'
                      : details,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'View profile',
            onPressed: () => context.push('/artisan/profile'),
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }
}

class _DashboardData extends StatelessWidget {
  final List<Product> products;

  const _DashboardData({required this.products});

  @override
  Widget build(BuildContext context) {
    final published = products
        .where((product) => product.status == 'published')
        .length;
    final drafts = products
        .where((product) => product.status == 'draft')
        .length;
    final outOfStock = products
        .where((product) => product.availableStock <= 0)
        .length;

    return Column(
      children: [
        Row(
          children: [
            _Stat(
              label: 'Total',
              value: products.length,
              onTap: () => context.push('/artisan/products'),
            ),
            const SizedBox(width: 8),
            _Stat(
              label: 'Published',
              value: published,
              onTap: () => context.push('/artisan/products'),
            ),
            const SizedBox(width: 8),
            _Stat(
              label: 'Drafts',
              value: drafts,
              onTap: () => context.push('/artisan/products'),
            ),
            const SizedBox(width: 8),
            _Stat(
              label: 'Out of stock',
              value: outOfStock,
              onTap: () => context.push('/artisan/products'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _OrdersSummary(),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent products', style: AppTextStyles.sectionTitle),
            TextButton(
              onPressed: () => context.push('/artisan/products'),
              child: const Text('View all'),
            ),
          ],
        ),
        if (products.isEmpty)
          _EmptyProducts()
        else
          ...products
              .take(3)
              .map((product) => _RecentProduct(product: product)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback onTap;
  const _Stat({required this.label, required this.value, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _OrdersSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          color: AppColors.primary,
          size: 30,
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Orders', style: AppTextStyles.sectionTitle),
              SizedBox(height: 3),
              Text(
                'No orders yet. Orders will appear when customers purchase your products.',
                style: AppTextStyles.bodySecondary,
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => context.push('/artisan/orders'),
          child: const Text('View all'),
        ),
      ],
    ),
  );
}

class _RecentProduct extends StatelessWidget {
  final Product product;
  const _RecentProduct({required this.product});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: AppColors.primaryLight,
        child: Icon(Icons.inventory_2_outlined, color: AppColors.primary),
      ),
      title: Text(
        product.craftTitle?.trim().isNotEmpty == true
            ? product.craftTitle!.trim()
            : 'Untitled product',
      ),
      subtitle: Text(
        product.status == 'published'
            ? 'Published • ${product.availableStock} in stock'
            : 'Draft • ${product.availableStock} in stock',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/artisan/products/edit', extra: product),
    ),
  );
}

class _EmptyProducts extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.inventory_2_outlined,
          size: 36,
          color: AppColors.primary,
        ),
        const SizedBox(height: 8),
        const Text('Your catalogue is ready for its first product.'),
        TextButton(
          onPressed: () => context.push('/artisan/products/add'),
          child: const Text('Add product'),
        ),
      ],
    ),
  );
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      _Action(
        icon: Icons.add,
        label: 'Add product',
        onTap: () => context.push('/artisan/products/add'),
      ),
      _Action(
        icon: Icons.inventory_2_outlined,
        label: 'Manage products',
        onTap: () => context.push('/artisan/products'),
      ),
      _Action(
        icon: Icons.receipt_long_outlined,
        label: 'View orders',
        onTap: () => context.push('/artisan/orders'),
      ),
      _Action(
        icon: Icons.edit_outlined,
        label: 'Edit profile',
        onTap: () => context.push('/artisan/profile/edit'),
      ),
    ],
  );
}

class _ProfileCompletion extends StatelessWidget {
  const _ProfileCompletion();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_circle_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete your artisan profile',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 3),
                Text(
                  'Help customers learn about your craft.',
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/artisan/profile/edit'),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Action({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 50) / 2,
    child: OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
    ),
  );
}

class _SectionError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _SectionError({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(message, style: AppTextStyles.bodySecondary),
      TextButton(onPressed: onRetry, child: const Text('Retry')),
    ],
  );
}

class _Avatar extends StatelessWidget {
  final AppUser? user;
  final double radius;
  const _Avatar({required this.user, required this.radius});
  @override
  Widget build(BuildContext context) {
    final url = user?.profileImageUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.surface,
      backgroundImage: url != null && url.isNotEmpty
          ? NetworkImage(url)
          : const AssetImage('assets/images/artisan_profile.png'),
      child: null,
    );
  }
}
