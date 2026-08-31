import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_button.dart';
import '../products/add_product_screen.dart';
import '../products/products_screen.dart';


class ArtisanDashboardScreen extends StatelessWidget {
  const ArtisanDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Viraasat AI',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // GREETING

            const Text(
              'Namaste, Artisan 👋',
              style: AppTextStyles.heading,
            ),

            const SizedBox(height: 6),

            const Text(
              'Bring your craft to the world.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 28),

            // MAIN ACTION

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(22),
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: AppColors.primary,
                    size: 32,
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Showcase your craftsmanship',
                    style: AppTextStyles.sectionTitle,
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Upload your craft, describe it in your '
                    'own language and let AI help tell its story.',
                    style: AppTextStyles.bodySecondary,
                  ),

                  const SizedBox(height: 18),

                  AppButton(
                    label: 'Add New Product',
                    icon: Icons.add,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AddProductScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // QUICK ACTIONS

            const Text(
              'Quick Actions',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 14),

            Row(
              children: [

                Expanded(
                  child: _DashboardAction(
                    icon: Icons.inventory_2_outlined,
                    title: 'My Products',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ProductsScreen(),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: _DashboardAction(
                    icon: Icons.person_outline,
                    title: 'My Profile',
                    onTap: () {
                      context.push('/artisan/profile');
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // STATS

            const Text(
              'Your Progress',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '0',
                    label: 'Products',
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _StatCard(
                    value: '0',
                    label: 'Views',
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _StatCard(
                    value: '0',
                    label: 'Orders',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DashboardAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(18),

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.border,
          ),
        ),

        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: AppColors.primary,
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 8,
      ),

      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }
}