import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _craftController = TextEditingController();
  final _originController = TextEditingController();
  final _bioController = TextEditingController();

  File? _profileImage;
  String _language = 'English';
  bool _initialized = false;

  static const List<String> _languages = [
    'English',
    'Hindi',
    'Bengali',
    'Gujarati',
    'Marathi',
    'Tamil',
    'Telugu',
    'Kannada',
    'Punjabi',
    'Rajasthani',
  ];

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (!_initialized && user != null) {
      _initializeFields(user);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          20,
          10,
          20,
          30,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Center(
              child: GestureDetector(
                onTap: pickProfileImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor:
                          AppColors.primaryLight,
                      backgroundImage:
                          _profileImage != null
                              ? FileImage(
                                  _profileImage!,
                                )
                              : null,
                      child: _profileImage == null
                          ? const Icon(
                              Icons.person,
                              size: 52,
                              color:
                                  AppColors.primary,
                            )
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding:
                            const EdgeInsets.all(8),
                        decoration:
                            const BoxDecoration(
                          color:
                              AppColors.primary,
                          shape:
                              BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Center(
              child: Text(
                'Profile photo upload will be connected next.',
                style:
                    AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Name',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _nameController,
              hint: 'Your name',
            ),

            const SizedBox(height: 22),

            const Text(
              'Craft / Specialization',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _craftController,
              hint: 'What craft do you specialize in?',
            ),

            const SizedBox(height: 22),

            const Text(
              'Origin',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _originController,
              hint: 'Where are you from?',
            ),

            const SizedBox(height: 22),

            const Text(
              'About You',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _bioController,
              hint:
                  'Tell people about yourself and your craft...',
              maxLines: 6,
            ),

            const SizedBox(height: 22),

            const Text(
              'Preferred Language',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: _languages.contains(_language)
                  ? _language
                  : 'English',
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14),
                ),
              ),
              items: _languages.map((language) {
                return DropdownMenuItem<String>(
                  value: language,
                  child: Text(language),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _language = value;
                });
              },
            ),

            const SizedBox(height: 30),

            AppButton(
              label: authState.isLoading
                  ? 'Saving...'
                  : 'Save Changes',
              icon: Icons.check,
              onPressed: authState.isLoading
                  ? null
                  : saveProfile,
            ),
          ],
        ),
      ),
    );
  }

  void _initializeFields(dynamic user) {
    _nameController.text = user.name;
    _craftController.text = user.craft;
    _originController.text = user.origin;
    _bioController.text = user.bio;
    _language = user.language;
    _initialized = true;
  }

  Future<void> pickProfileImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) {
      return;
    }

    setState(() {
      _profileImage = File(image.path);
    });
  }

  Future<void> saveProfile() async {
    final name = _nameController.text.trim();
    final craft = _craftController.text.trim();
    final origin = _originController.text.trim();
    final bio = _bioController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name is required.'),
        ),
      );
      return;
    }

    try {
      await ref
          .read(authProvider.notifier)
          .updateProfile(
            name: name,
            craft: craft,
            origin: origin,
            bio: bio,
            language: _language,
          );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile updated successfully!',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not update profile: $error',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _craftController.dispose();
    _originController.dispose();
    _bioController.dispose();

    super.dispose();
  }
}