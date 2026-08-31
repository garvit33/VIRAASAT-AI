import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ArtisanProfileScreen extends StatelessWidget {
  const ArtisanProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // PROFILE HEADER

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),

              child: Column(
                children: [

                  CircleAvatar(
                    radius: 48,
                    backgroundColor:
                        AppColors.primaryLight,
                    child: const Icon(
                      Icons.person,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Artisan Name',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'Traditional Craft Artisan',
                    style:
                        AppTextStyles.bodySecondary,
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'artisan@example.com',
                    style:
                        AppTextStyles.bodySecondary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ABOUT

            _ProfileSection(
              title: 'About Your Craft',
              child: const Text(
                'Share your story, tradition and craftsmanship '
                'with people who want to discover your work.',
                style: AppTextStyles.bodySecondary,
              ),
            ),

            const SizedBox(height: 16),

            // DETAILS

            _ProfileSection(
              title: 'Craft Details',
              child: Column(
                children: const [
                  _ProfileDetail(
                    icon: Icons.location_on_outlined,
                    title: 'Origin',
                    value: 'Rajasthan',
                  ),

                  _ProfileDetail(
                    icon: Icons.palette_outlined,
                    title: 'Specialization',
                    value: 'Traditional Handicrafts',
                  ),

                  _ProfileDetail(
                    icon: Icons.language,
                    title: 'Language',
                    value: 'Hindi',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // GI

            _ProfileSection(
              title: 'GI Tag',
              child: Row(
                children: const [
                  Icon(
                    Icons.verified_outlined,
                    color: AppColors.primary,
                  ),

                  SizedBox(width: 10),

                  Text(
                    'Not Verified',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // EDIT

            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const EditProfileScreen(),
                    ),
                  );
                },

                icon: const Icon(
                  Icons.edit_outlined,
                ),

                label: const Text(
                  'Edit Profile',
                ),

                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 16,
                  ),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _ProfileSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            title,
            style: AppTextStyles.sectionTitle,
          ),

          const SizedBox(height: 12),

          child,
        ],
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileDetail({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),

      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style:
                      AppTextStyles.bodySecondary,
                ),

                const SizedBox(height: 2),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}