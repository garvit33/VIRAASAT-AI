import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _craftController = TextEditingController();
  final _originController = TextEditingController();
  final _bioController = TextEditingController();

  File? _profileImage;

  // --------------------------------------------------
  // PICK PROFILE IMAGE
  // --------------------------------------------------

  Future<void> pickProfileImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      _profileImage = File(image.path);
    });
  }

  // --------------------------------------------------
  // SAVE
  // --------------------------------------------------

  void saveProfile() {
    // Backend profile update will be connected here.
    // _profileImage will later be uploaded to storage.

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Profile updated successfully!',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _craftController.dispose();
    _originController.dispose();
    _bioController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

            // --------------------------------------------------
            // PROFILE IMAGE
            // --------------------------------------------------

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
                'Tap to change profile photo',
                style:
                    AppTextStyles.bodySecondary,
              ),
            ),

            const SizedBox(height: 30),

            // --------------------------------------------------
            // NAME
            // --------------------------------------------------

            const Text(
              'Name',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller:
                  _nameController,
              hint:
                  'Your name',
            ),

            const SizedBox(height: 22),

            // --------------------------------------------------
            // CRAFT
            // --------------------------------------------------

            const Text(
              'Craft / Specialization',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller:
                  _craftController,
              hint:
                  'What craft do you specialize in?',
            ),

            const SizedBox(height: 22),

            // --------------------------------------------------
            // ORIGIN
            // --------------------------------------------------

            const Text(
              'Origin',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller:
                  _originController,
              hint:
                  'Where are you from?',
            ),

            const SizedBox(height: 22),

            // --------------------------------------------------
            // BIO
            // --------------------------------------------------

            const Text(
              'About You',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller:
                  _bioController,
              hint:
                  'Tell people about yourself and your craft...',
              maxLines: 6,
            ),

            const SizedBox(height: 30),

            // --------------------------------------------------
            // SAVE
            // --------------------------------------------------

            AppButton(
              label:
                  'Save Changes',
              icon:
                  Icons.check,
              onPressed:
                  saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}