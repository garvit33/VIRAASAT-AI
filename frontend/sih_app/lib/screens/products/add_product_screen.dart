import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/add_product_provider.dart';
import '../../widgets/ai_generate_button.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/image_upload_widget.dart';
import '../../widgets/voice_input_widget.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() =>
      _AddProductScreenState();
}

class _AddProductScreenState
    extends ConsumerState<AddProductScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _originController = TextEditingController();
  final _materialController = TextEditingController();
  final _techniqueController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();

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

  final notifier = ref.read(addProductProvider.notifier);

  notifier.addImage(File(image.path));

  final index = ref.read(addProductProvider).images.length - 1;

  await notifier.uploadImage(index);
}

//image proccesing

  Future<void> processImage(int index) async {
  final notifier =
      ref.read(addProductProvider.notifier);

  notifier.setImageProcessing(
    index,
    ImageProcessingStatus.processing,
  );

  // TEMPORARY ONLY.
  // Replace this section with the backend
  // image-processing API later.

  await Future.delayed(
    const Duration(seconds: 2),
  );

  notifier.setImageProcessing(
    index,
    ImageProcessingStatus.completed,
  );
}
//enhance img 

 Future<void> enhanceImage(int index) async {
  final notifier =
      ref.read(addProductProvider.notifier);

  notifier.setImageProcessing(
    index,
    ImageProcessingStatus.processing,
  );

  // TEMPORARY DEMO.
  // Backend image-processing API will replace this.

  await Future.delayed(
    const Duration(seconds: 2),
  );

  // For now we don't have a real processed URL.
  // Backend will eventually provide one.
  notifier.setImageProcessing(
    index,
    ImageProcessingStatus.completed,
  );
}

  // --------------------------------------------------
  // AI DESCRIPTION
  // --------------------------------------------------

  Future<void> generateDescription() async {
    final story = ref
        .read(addProductProvider)
        .artisanStory
        .trim();

    if (story.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tell us about your craft first.',
          ),
        ),
      );
      return;
    }

    // Backend AI integration will be connected here.
  }

  // --------------------------------------------------
  // AI CATEGORY
  // --------------------------------------------------

  Future<void> detectCategory() async {
    // Backend LLM integration will be connected here.
  }

  // --------------------------------------------------
  // AI CRAFT TECHNIQUE
  // --------------------------------------------------

  Future<void> detectCraftTechnique() async {
    // Backend LLM integration will be connected here.
  }

  // --------------------------------------------------
  // AI PRICE
  // --------------------------------------------------

  Future<void> suggestPrice() async {
    // Backend AI pricing integration will be connected here.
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
    _originController.dispose();
    _materialController.dispose();
    _techniqueController.dispose();
    _categoryController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(addProductProvider);

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Add Product',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // --------------------------------------------------
            // HEADER
            // --------------------------------------------------

            const Text(
              'Share your craft',
              style: AppTextStyles.heading,
            ),

            const SizedBox(height: 6),

            const Text(
              'Tell your story and let Viraasat AI '
              'help you present it.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 28),

            // --------------------------------------------------
            // PRODUCT IMAGES
            // --------------------------------------------------

            const Text(
              'Product Images',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            ImageUploadWidget(
              images: productState.images,

              onAddImage: pickImage,

              onRemoveImage: (index) {
                ref
                    .read(addProductProvider.notifier)
                    .removeImage(index);
              },

              onEnhanceImage: (index) {
                enhanceImage(index);
              },

              onUseOriginal: (index) {
                ref
                    .read(addProductProvider.notifier)
                    .useOriginalImage(index);
              },

              onUseEnhanced: (index) {
                ref
                    .read(addProductProvider.notifier)
                    .useEnhancedImage(index);
              },
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // PRODUCT TITLE
            // --------------------------------------------------

            const Text(
              'Product Title',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _nameController,
              hint: 'What is this craft called?',
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // ARTISAN STORY
            // --------------------------------------------------

            const Text(
              'Tell us about your craft',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 6),

            const Text(
              'Speak or type naturally in your own language.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 12),

            VoiceInputWidget(
              language: productState.selectedLanguage,
              languages: languages,
              inputText: productState.artisanStory,

              onLanguageChanged: (value) {
                ref
                    .read(addProductProvider.notifier)
                    .setLanguage(value);
              },

              onTextChanged: (value) {
                ref
                    .read(addProductProvider.notifier)
                    .setArtisanStory(value);
              },

              onAudioRecorded: (file) async {
                final path = await ref
                    .read(addProductProvider.notifier)
                    .uploadAudio(file);

                if (path != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Voice recording uploaded'),
                    ),
                  );
                }
              },
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // AI PRODUCT DESCRIPTION
            // --------------------------------------------------

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Product Description',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),

                AIGenerateButton(
                  isGenerating:
                      productState.isGeneratingDescription,
                  onPressed: generateDescription,
                ),
              ],
            ),

            const SizedBox(height: 6),

            const Text(
              'AI turns your story into a polished description.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _descriptionController,
              hint: 'Your product description...',
              maxLines: 6,
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // ORIGIN
            // --------------------------------------------------

            const Text(
              'Origin',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _originController,
              hint: 'Where is this craft from?',
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // MATERIAL
            // --------------------------------------------------

            const Text(
              'Material',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _materialController,
              hint: 'What material is it made from?',
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // CRAFT TECHNIQUE
            // --------------------------------------------------

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Craft Technique',
                  style: AppTextStyles.sectionTitle,
                ),

                TextButton.icon(
                  onPressed: detectCraftTechnique,
                  icon: const Icon(
                    Icons.auto_awesome,
                    size: 18,
                  ),
                  label: const Text('Detect'),
                ),
              ],
            ),

            const SizedBox(height: 6),

            const Text(
              'AI can identify the technique from your story.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _techniqueController,
              hint: 'e.g. Hand painting, weaving...',
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // CATEGORY
            // --------------------------------------------------

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Category',
                  style: AppTextStyles.sectionTitle,
                ),

                TextButton.icon(
                  onPressed: detectCategory,
                  icon: const Icon(
                    Icons.auto_awesome,
                    size: 18,
                  ),
                  label: const Text('Detect with AI'),
                ),
              ],
            ),

            const SizedBox(height: 6),

            const Text(
              'AI can automatically identify the product category.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _categoryController,
              hint: 'AI will automatically fill this',
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // PRICE
            // --------------------------------------------------

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Price',
                  style: AppTextStyles.sectionTitle,
                ),

                TextButton.icon(
                  onPressed: suggestPrice,
                  icon: const Icon(
                    Icons.auto_awesome,
                    size: 18,
                  ),
                  label: const Text(
                    'Suggest with AI',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            AppTextField(
              controller: _priceController,
              hint: 'Enter price in ₹',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 25),

            // --------------------------------------------------
            // GI TAG
            // --------------------------------------------------

            const Text(
              'GI Tag Status',
              style: AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 10),

            Container(
  decoration: BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: AppColors.border,
    ),
  ),
  child: RadioGroup<bool>(
    groupValue: productState.giTagVerified,
    onChanged: (value) {
      if (value == null) return;

      ref
          .read(addProductProvider.notifier)
          .setGiTagVerified(value);
    },
    child: Column(
      children: [
        RadioListTile<bool>(
          value: true,
          title: const Text(
            'GI Tag Verified',
          ),
          subtitle: const Text(
            'This product has a GI tag.',
          ),
        ),

        RadioListTile<bool>(
          value: false,
          title: const Text(
            'Not GI Tag Verified',
          ),
          subtitle: const Text(
            'This product does not have a GI tag.',
          ),
        ),
      ],
    ),
  ),
),

            const SizedBox(height: 30),

            // --------------------------------------------------
            // PUBLISH
            // --------------------------------------------------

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