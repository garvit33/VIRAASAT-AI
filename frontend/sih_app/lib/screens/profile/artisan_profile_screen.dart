import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';

class ArtisanProfileScreen extends ConsumerWidget {
  const ArtisanProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final products = ref.watch(productsProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/artisan/profile/edit'),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _ProfileHeader(user: user),
          const SizedBox(height: 20),
          _ProfileSection(
            title: 'Personal information',
            child: Column(
              children: [
                _Detail(
                  icon: Icons.person_outline,
                  label: 'Name',
                  value: _orNotAdded(user.name),
                ),
                _Detail(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user.email,
                ),
                _Detail(
                  icon: Icons.language_outlined,
                  label: 'Language',
                  value: user.language,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _ProfileSection(
            title: 'Artisan identity',
            child: Column(
              children: [
                _Detail(
                  icon: Icons.palette_outlined,
                  label: 'Craft',
                  value: _orNotAdded(user.craft),
                ),
                _Detail(
                  icon: Icons.location_on_outlined,
                  label: 'Origin',
                  value: _orNotAdded(user.origin),
                ),
                _Detail(
                  icon: Icons.auto_stories_outlined,
                  label: 'Bio',
                  value: _orNotAdded(user.bio),
                  last: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Your activity', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 10),
          products.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => const _ProfileNote(
              'Product statistics are currently unavailable.',
            ),
            data: (items) => _Stats(
              items: items.length,
              published: items
                  .where((product) => product.status == 'published')
                  .length,
            ),
          ),
          const SizedBox(height: 20),
          _ProfileActions(onLogout: () => _logout(context, ref)),
        ],
      ),
    );
  }

  static String _orNotAdded(String value) =>
      value.trim().isEmpty ? 'Not added' : value;

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authProvider.notifier).logout();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to log out. Please try again.')),
        );
      }
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  final AppUser user;
  const _ProfileHeader({required this.user});
  @override
  Widget build(BuildContext context) {
    final imageUrl = user.profileImageUrl;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.surface,
            backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                ? NetworkImage(imageUrl)
                : null,
            child: imageUrl == null || imageUrl.isEmpty
                ? const Icon(
                    Icons.person_outline,
                    size: 42,
                    color: AppColors.primary,
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            user.name.trim().isEmpty ? 'Artisan' : user.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          if (user.craft.trim().isNotEmpty ||
              user.origin.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (user.craft.trim().isNotEmpty) user.craft,
                if (user.origin.trim().isNotEmpty) user.origin,
              ].join(' • '),
              style: AppTextStyles.bodySecondary,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _ProfileSection({required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool last;
  const _Detail({
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.bodySecondary),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Stats extends StatelessWidget {
  final int items;
  final int published;
  const _Stats({required this.items, required this.published});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      _Stat(value: '$items', label: 'Products'),
      const SizedBox(width: 10),
      _Stat(value: '$published', label: 'Published'),
      const SizedBox(width: 10),
      const _Stat(value: '—', label: 'Orders'),
    ],
  );
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Text(label, style: AppTextStyles.bodySecondary),
        ],
      ),
    ),
  );
}

class _ProfileActions extends StatelessWidget {
  final Future<void> Function() onLogout;
  const _ProfileActions({required this.onLogout});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        onPressed: () => context.push('/artisan/profile/edit'),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Edit Profile'),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => context.push('/artisan/products'),
        icon: const Icon(Icons.inventory_2_outlined),
        label: const Text('Manage Products'),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => context.push('/artisan/orders'),
        icon: const Icon(Icons.receipt_long_outlined),
        label: const Text('Orders'),
      ),
      const SizedBox(height: 10),
      TextButton.icon(
        onPressed: onLogout,
        icon: const Icon(Icons.logout, color: AppColors.error),
        label: const Text('Log out', style: TextStyle(color: AppColors.error)),
      ),
    ],
  );
}

class _ProfileNote extends StatelessWidget {
  final String message;
  const _ProfileNote(this.message);
  @override
  Widget build(BuildContext context) =>
      Text(message, style: AppTextStyles.bodySecondary);
}
