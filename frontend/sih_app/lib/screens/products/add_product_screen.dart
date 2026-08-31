import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_generate_button.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/image_upload_widget.dart';
import '../../widgets/voice_input_widget.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  File? selectedImage;

  bool isListening = false;
  bool isGenerating = false;

  String selectedLanguage = 'Hindi';

  final languages = [
    'Hindi',
    'English',
    'Bengali',
    'Gujarati',
    'Marathi',
    'Tamil',
    'Telugu',
    'Rajasthani',
  ];

  // --------------------------------------------------
  // IMAGE PICKER
  // --------------------------------------------------

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      selectedImage = File(image.path);
    });
  }

  // --------------------------------------------------
  // AI DESCRIPTION
  // --------------------------------------------------

  Future<void> generateDescription() async {
    setState(() {
      isGenerating = true;
    });

    await Future.delayed(
      const Duration(seconds: 1),
    );

    _descriptionController.text =
        'Handcrafted with traditional techniques, this beautiful piece '
        'represents the rich cultural heritage of Rajasthan. Each detail '
        'is carefully created by skilled artisans, making every piece unique.';

    setState(() {
      isGenerating = false;
    });
  }

  // --------------------------------------------------
  // VOICE INPUT
  // --------------------------------------------------

  Future<void> toggleListening() async {
    setState(() {
      isListening = !isListening;
    });

    if (isListening) {
      await Future.delayed(
        const Duration(seconds: 2),
      );

      _nameController.text =
          'Handcrafted Blue Pottery';

      setState(() {
        isListening = false;
      });
    }
  }

  // --------------------------------------------------
  // PUBLISH
  // --------------------------------------------------

  void publishProduct() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Product added successfully!',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------

      appBar: AppBar(
        title: const Text(
          'Add Product',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      // ---------------- BODY ----------------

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

            // ---------------- HEADER ----------------

            const Text(
              'Share your craft',
              style: AppTextStyles.heading,
            ),

            const SizedBox(height: 6),

            const Text(
              'Tell your story. We will help you present it.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 28),

            // ---------------- IMAGE ----------------

            const Text(
              'Product Image',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            ImageUploadWidget(
              image: selectedImage,

              onTap: pickImage,

              onRemove: () {
                setState(() {
                  selectedImage = null;
                });
              },
            ),

            const SizedBox(height: 25),

            // ---------------- PRODUCT NAME ----------------

            const Text(
              'Product Name',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _nameController,
              hint: 'What is this craft called?',
            ),

            const SizedBox(height: 25),

            // ---------------- VOICE ----------------

            const Text(
              'Describe your craft',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 6),

            const Text(
              'Speak naturally in your own language.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 12),

            VoiceInputWidget(
              isListening: isListening,

              language: selectedLanguage,

              languages: languages,

              onMicPressed: toggleListening,

              onLanguageChanged: (value) {
                setState(() {
                  selectedLanguage = value;
                });
              },
            ),

            const SizedBox(height: 25),

            // ---------------- DESCRIPTION ----------------

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  'Description',
                  style: AppTextStyles.sectionTitle,
                ),

                AIGenerateButton(
                  isGenerating: isGenerating,
                  onPressed: generateDescription,
                ),
              ],
            ),

            const SizedBox(height: 8),

            AppTextField(
              controller: _descriptionController,
              hint: 'Tell buyers about your product...',
              maxLines: 6,
            ),

            const SizedBox(height: 30),

            // ---------------- PUBLISH ----------------

            AppButton(
              label: 'Publish Product',
              icon: Icons.publish,
              onPressed: publishProduct,
            ),
          ],
        ),
      ),
    );
  }
}