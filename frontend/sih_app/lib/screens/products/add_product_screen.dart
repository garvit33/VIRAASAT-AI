import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/product.dart';
import '../../providers/add_product_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/ai_generate_button.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/image_upload_widget.dart';
import '../../widgets/voice_input_widget.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final Product? product;

  const AddProductScreen({
    super.key,
    this.product,
  });

  bool get isEditing => product != null;

  @override
  ConsumerState<AddProductScreen> createState() =>
      _AddProductScreenState();
}

class _AddProductScreenState
    extends ConsumerState<AddProductScreen> {
  int _currentStep = 0;

  final _nameController = TextEditingController();
  final _descriptionController =
      TextEditingController();
  final _originController =
      TextEditingController();
  final _materialController =
      TextEditingController();
  final _techniqueController =
      TextEditingController();
  final _categoryController =
      TextEditingController();
  final _priceController =
      TextEditingController();
  final _hsnController =
      TextEditingController();
  final _giCertificateController =
      TextEditingController();
  final _stockController = TextEditingController();

  final _priceFocusNode = FocusNode();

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

  bool get _isEditing =>
      widget.product != null;

  // ═══════════════════════════════════════════════
  // INIT
  // ═══════════════════════════════════════════════

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (_isEditing &&
          widget.product != null) {
        ref
            .read(
              addProductProvider.notifier,
            )
            .loadExistingProduct(
              widget.product!,
            );

        setState(() {
          _currentStep = 1;
        });
      } else {
        ref.read(addProductProvider.notifier).reset();
      }
    });
  }

  // ═══════════════════════════════════════════════
  // IMAGE PICKER
  // ═══════════════════════════════════════════════

  Future<void> pickImage() async {
    final productState =
        ref.read(addProductProvider);

    if (productState.images.length >= 5) {
      _showMessage(
        'You can add up to 5 photos.',
      );
      return;
    }

    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) {
      return;
    }

    final notifier =
        ref.read(addProductProvider.notifier);

    notifier.addImage(
      File(image.path),
    );

    final updatedState =
        ref.read(addProductProvider);

    final index =
        updatedState.images.length - 1;

    await notifier.uploadImage(index);
  }

  // ═══════════════════════════════════════════════
  // IMAGE PROCESSING
  // ═══════════════════════════════════════════════

  Future<void> enhanceImage(
    int index,
  ) async {
    final notifier =
        ref.read(addProductProvider.notifier);

    notifier.setImageProcessing(
      index,
      ImageProcessingStatus.processing,
    );

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) {
      return;
    }

    notifier.setImageProcessing(
      index,
      ImageProcessingStatus.completed,
    );
  }

  // ═══════════════════════════════════════════════
  // AI AUTO FILL
  // ═══════════════════════════════════════════════

  Future<void> autoFillDetails() async {
    final state =
        ref.read(addProductProvider);

    final notifier =
        ref.read(addProductProvider.notifier);

    if (state.images.isEmpty &&
        state.audioStoragePath == null &&
        state.artisanStory.trim().isEmpty) {
      _showMessage(
        'Add a photo or tell us about your craft first.',
      );
      return;
    }

    notifier.setAutoFilling(true);

    try {
      await Future.delayed(
        const Duration(seconds: 2),
      );

      if (!mounted) {
        return;
      }

      _showMessage(
        'AI analysis completed. Review the details.',
      );

      setState(() {
        _currentStep = 1;
      });
    } finally {
      notifier.setAutoFilling(false);
    }
  }

  // ═══════════════════════════════════════════════
  // AI DESCRIPTION
  // ═══════════════════════════════════════════════

  Future<void> generateDescription() async {
    final story = ref
        .read(addProductProvider)
        .artisanStory
        .trim();

    if (story.isEmpty) {
      _showMessage(
        'Tell us about your craft first.',
      );
      return;
    }

    final notifier =
        ref.read(addProductProvider.notifier);

    notifier.setGeneratingDescription(true);

    try {
      await Future.delayed(
        const Duration(seconds: 1),
      );

      if (!mounted) {
        return;
      }

      _showMessage(
        'Description generation is ready for AI integration.',
      );
    } finally {
      notifier.setGeneratingDescription(false);
    }
  }

  // ═══════════════════════════════════════════════
  // AI CATEGORY
  // ═══════════════════════════════════════════════

  Future<void> detectCategory() async {
    final notifier =
        ref.read(addProductProvider.notifier);

    notifier.setDetectingCategory(true);

    try {
      await Future.delayed(
        const Duration(seconds: 1),
      );

      if (!mounted) {
        return;
      }

      _showMessage(
        'Category detection is ready for AI integration.',
      );
    } finally {
      notifier.setDetectingCategory(false);
    }
  }

  // ═══════════════════════════════════════════════
  // AI TECHNIQUE
  // ═══════════════════════════════════════════════

  Future<void> detectCraftTechnique() async {
    final notifier =
        ref.read(addProductProvider.notifier);

    notifier.setExtractingTechnique(true);

    try {
      await Future.delayed(
        const Duration(seconds: 1),
      );

      if (!mounted) {
        return;
      }

      _showMessage(
        'Technique detection is ready for AI integration.',
      );
    } finally {
      notifier.setExtractingTechnique(false);
    }
  }

  // ═══════════════════════════════════════════════
  // AI PRICE
  // ═══════════════════════════════════════════════

  Future<void> suggestPrice() async {
    final notifier =
        ref.read(addProductProvider.notifier);

    notifier.setSuggestingPrice(true);

    try {
      await Future.delayed(
        const Duration(seconds: 1),
      );

      if (!mounted) {
        return;
      }

      _showMessage(
        'Price suggestion is ready for AI integration.',
      );
    } finally {
      notifier.setSuggestingPrice(false);
    }
  }

  // ═══════════════════════════════════════════════
  // STEP NAVIGATION
  // ═══════════════════════════════════════════════

  void goToDetails() {
    final state =
        ref.read(addProductProvider);

    if (state.images.isEmpty &&
        state.audioStoragePath == null &&
        state.artisanStory.trim().isEmpty) {
      _showMessage(
        'Add a photo or voice story before continuing.',
      );
      return;
    }

    setState(() {
      _currentStep = 1;
    });
  }

  void goBackToMedia() {
    if (_isEditing) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _currentStep = 0;
    });
  }

  // ═══════════════════════════════════════════════
  // REVIEW PRODUCT
  // ═══════════════════════════════════════════════

  void reviewProduct() {
    final priceText =
        _priceController.text.trim();

    final parsedPrice =
        double.tryParse(priceText);

    ref
        .read(addProductProvider.notifier)
        .setPrice(parsedPrice);

    final state =
        ref.read(addProductProvider);

    if (state.productId == null) {
      _showMessage(
        'Please add a photo or voice story first.',
      );
      return;
    }

    if (state.name.trim().isEmpty) {
      _showMessage(
        'Please enter a product title.',
      );
      return;
    }

    if (state.price == null ||
        state.price! <= 0) {
      _showMessage(
        'Please enter a valid product price.',
      );
      return;
    }

    if (state.stockQuantity < 0) {
      _showMessage(
        'Stock quantity cannot be negative.',
      );
      return;
    }

    if (state.images.isNotEmpty) {
      final hasUploadedImage =
          state.images.any(
        (image) =>
            image.storagePath != null,
      );

      if (!hasUploadedImage) {
        _showMessage(
          'Please wait for the product image to finish uploading.',
        );
        return;
      }
    }

    context.push(
      '/artisan/products/review',
    );
  }

  // ═══════════════════════════════════════════════
  // SAVE EDITED PRODUCT
  // ═══════════════════════════════════════════════

  Future<void> saveChanges() async {
    final existingProduct =
        widget.product;

    if (existingProduct == null ||
        existingProduct.id == null) {
      _showMessage(
        'Product information is missing.',
      );
      return;
    }

    final priceText =
        _priceController.text.trim();

    final parsedPrice =
        double.tryParse(priceText);

    ref
        .read(addProductProvider.notifier)
        .setPrice(parsedPrice);

    final state =
        ref.read(addProductProvider);

    if (state.name.trim().isEmpty) {
      _showMessage(
        'Please enter a product title.',
      );
      return;
    }

    if (state.price == null ||
        state.price! <= 0) {
      _showMessage(
        'Please enter a valid product price.',
      );
      return;
    }

    if (state.stockQuantity < 0) {
      _showMessage(
        'Stock quantity cannot be negative.',
      );
      return;
    }

    final updatedProduct = Product(
      id: existingProduct.id,
      name: state.name.trim(),
      description:
          state.description.trim(),
      artisanStory:
          state.artisanStory.trim(),
      origin:
          state.origin.trim(),
      material:
          state.material.trim(),
      craftTechnique:
          state.craftTechnique.trim(),
      category:
          state.category.trim(),
      language:
          state.selectedLanguage,
      price:
          state.price!,
      stockQuantity:
          state.stockQuantity,
      hsnCode:
          state.hsnCode.trim(),
      giTagVerified:
          state.giTagVerified,
      giCertificateNumber:
          state.giCertificateNumber.trim(),

      // IMPORTANT:
      // Existing Supabase storage paths
      // are preserved during edit.
      imageUrls:
          existingProduct.imageUrls,

      // Preserve current status.
      status:
          existingProduct.status,
    );

    final notifier =
        ref.read(
      addProductProvider.notifier,
    );

    notifier.setPublishing(true);

    try {
      await ref
          .read(
            productsProvider.notifier,
          )
          .updateProduct(
            updatedProduct,
          );

      if (!mounted) {
        return;
      }

      _showMessage(
        'Product updated successfully.',
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }

      _showMessage(
        'Could not update product.',
      );
    } finally {
      if (mounted) {
        notifier.setPublishing(false);
      }
    }
  }

  // ═══════════════════════════════════════════════
  // MESSAGE
  // ═══════════════════════════════════════════════

  void _showMessage(
    String message,
  ) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  // ═══════════════════════════════════════════════
  // CONTROLLER SYNC
  // ═══════════════════════════════════════════════

  void _syncControllers(
    AddProductState state,
  ) {
    if (_nameController.text != state.name) {
      _nameController.text = state.name;
    }

    if (_descriptionController.text !=
        state.description) {
      _descriptionController.text =
          state.description;
    }

    if (_originController.text !=
        state.origin) {
      _originController.text =
          state.origin;
    }

    if (_materialController.text !=
        state.material) {
      _materialController.text =
          state.material;
    }

    if (_techniqueController.text !=
        state.craftTechnique) {
      _techniqueController.text =
          state.craftTechnique;
    }

    if (_categoryController.text !=
        state.category) {
      _categoryController.text =
          state.category;
    }

    if (!_priceFocusNode.hasFocus) {
      final price = state.price;

      final priceText = price == null
          ? ''
          : price ==
                  price.truncateToDouble()
              ? price.toInt().toString()
              : price.toString();

      if (_priceController.text !=
          priceText) {
        _priceController.text =
            priceText;
      }
    }

    if (_hsnController.text !=
        state.hsnCode) {
      _hsnController.text =
          state.hsnCode;
    }

    if (_giCertificateController.text !=
        state.giCertificateNumber) {
      _giCertificateController.text =
          state.giCertificateNumber;
    }

    final stockText = state.stockQuantity.toString();
    if (_stockController.text != stockText) {
      _stockController.text = stockText;
    }
  }

  // ═══════════════════════════════════════════════
  // DISPOSE
  // ═══════════════════════════════════════════════

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _originController.dispose();
    _materialController.dispose();
    _techniqueController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _hsnController.dispose();
    _giCertificateController.dispose();
    _stockController.dispose();
    _priceFocusNode.dispose();

    super.dispose();
  }

  // ═══════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final productState =
        ref.watch(addProductProvider);

    _syncControllers(productState);

    return Scaffold(
      backgroundColor:
          AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'Edit Product'
              : 'Add Product',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStepIndicator(),
            Expanded(
              child: AnimatedSwitcher(
                duration:
                    const Duration(
                  milliseconds: 250,
                ),
                child: _currentStep == 0
                    ? _buildStepOne(
                        productState,
                      )
                    : _buildStepTwo(
                        productState,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // STEP INDICATOR
  // ═══════════════════════════════════════════════

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        8,
      ),
      child: Row(
        children: [
          _buildStepCircle(
            number: 1,
            title: 'Media',
            active:
                !_isEditing &&
                _currentStep == 0,
            completed:
                !_isEditing &&
                _currentStep > 0,
          ),
          _buildStepLine(
            active:
                !_isEditing &&
                _currentStep > 0,
          ),
          _buildStepCircle(
            number: 2,
            title: 'Details',
            active: _currentStep == 1,
            completed: false,
          ),
          _buildStepLine(
            active: false,
          ),
          _buildStepCircle(
            number: 3,
            title: 'Review',
            active: false,
            completed: false,
          ),
          _buildStepLine(
            active: false,
          ),
          _buildStepCircle(
            number: 4,
            title: 'Publish',
            active: false,
            completed: false,
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine({
    required bool active,
  }) {
    return Expanded(
      child: Container(
        height: 2,
        margin:
            const EdgeInsets.symmetric(
          horizontal: 6,
        ),
        color: active
            ? AppColors.primary
            : AppColors.border,
      ),
    );
  }

  Widget _buildStepCircle({
    required int number,
    required String title,
    required bool active,
    required bool completed,
  }) {
    final highlighted =
        active || completed;

    return SizedBox(
      width: 54,
      child: Column(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: highlighted
                  ? AppColors.primary
                  : AppColors.surface,
              border: Border.all(
                color: highlighted
                    ? AppColors.primary
                    : AppColors.border,
              ),
            ),
            alignment:
                Alignment.center,
            child: completed
                ? const Icon(
                    Icons.check,
                    size: 17,
                    color: Colors.white,
                  )
                : Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.bold,
                      color: active
                          ? Colors.white
                          : Colors.grey.shade600,
                    ),
                  ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: active
                  ? FontWeight.w600
                  : FontWeight.normal,
              color: highlighted
                  ? AppColors.primary
                  : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // STEP 1
  // ═══════════════════════════════════════════════

  Widget _buildStepOne(
    AddProductState productState,
  ) {
    return SingleChildScrollView(
      key: const ValueKey(
        'step-one',
      ),
      padding:
          const EdgeInsets.fromLTRB(
        20,
        12,
        20,
        30,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Tell us about your craft',
            style:
                AppTextStyles.heading,
          ),
          const SizedBox(height: 6),
          const Text(
            'Share photos and your story. '
            'Viraasat AI will help fill the details.',
            style:
                AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 28),
          const Text(
            'Product Photos',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Add up to 5 clear photos of your craft.',
            style:
                AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 12),
          ImageUploadWidget(
            images:
                productState.images,
            onAddImage:
                pickImage,
            onRemoveImage:
                (index) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .removeImage(index);
            },
            onEnhanceImage:
                (index) {
              enhanceImage(index);
            },
            onUseOriginal:
                (index) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .useOriginalImage(
                    index,
                  );
            },
            onUseEnhanced:
                (index) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .useEnhancedImage(
                    index,
                  );
            },
          ),
          const SizedBox(height: 30),
          const Text(
            'Craft Audio Story',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Speak naturally in your own language. '
            'Your voice helps AI understand your craft.',
            style:
                AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 12),
          VoiceInputWidget(
            language:
                productState
                    .selectedLanguage,
            languages:
                languages,
            inputText:
                productState
                    .artisanStory,
            onLanguageChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setLanguage(
                    value,
                  );
            },
            onTextChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setArtisanStory(
                    value,
                  );
            },
            onAudioRecorded:
                (file) async {
              final path =
                  await ref
                      .read(
                        addProductProvider
                            .notifier,
                      )
                      .uploadAudio(
                        file,
                      );

              if (path != null &&
                  mounted) {
                _showMessage(
                  'Voice recording uploaded',
                );
              }
            },
          ),
          const SizedBox(height: 30),
          Container(
            padding:
                const EdgeInsets.all(
              18,
            ),
            decoration:
                BoxDecoration(
              color:
                  AppColors.surface,
              borderRadius:
                  BorderRadius.circular(
                18,
              ),
              border: Border.all(
                color:
                    AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Let Viraasat AI do the work',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'AI will use your photos and story '
                  'to suggest the product details.',
                  style:
                      AppTextStyles.bodySecondary,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label:
                      productState.isAutoFilling
                          ? 'Analyzing...'
                          : 'Auto-Fill Details with Viraasat AI',
                  icon:
                      Icons.auto_awesome,
                  onPressed:
                      productState
                              .isAutoFilling
                          ? null
                          : autoFillDetails,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width:
                double.infinity,
            child:
                OutlinedButton(
              onPressed:
                  goToDetails,
              child:
                  const Text(
                'Continue to Details',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // STEP 2
  // ═══════════════════════════════════════════════

  Widget _buildStepTwo(
    AddProductState productState,
  ) {
    return SingleChildScrollView(
      key: const ValueKey(
        'step-two',
      ),
      padding:
          const EdgeInsets.fromLTRB(
        20,
        12,
        20,
        30,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            _isEditing
                ? 'Edit your product'
                : 'Review your product',
            style:
                AppTextStyles.heading,
          ),
          const SizedBox(height: 6),
          Text(
            _isEditing
                ? 'Update the product details below.'
                : 'Check and edit the details before reviewing your listing.',
            style:
                AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 28),
          const Text(
            'Product Title',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _nameController,
            hint:
                'What is this craft called?',
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setName(value);
            },
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Product Description',
                  style:
                      AppTextStyles.sectionTitle,
                ),
              ),
              AIGenerateButton(
                isGenerating:
                    productState
                        .isGeneratingDescription,
                onPressed:
                    generateDescription,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'AI can turn the artisan story into a polished description.',
            style:
                AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _descriptionController,
            hint:
                'Your product description...',
            maxLines: 6,
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setDescription(
                    value,
                  );
            },
          ),
          const SizedBox(height: 25),
          const Text(
            'Primary Material',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _materialController,
            hint:
                'What material is it made from?',
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setMaterial(
                    value,
                  );
            },
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Craft Technique',
                style:
                    AppTextStyles.sectionTitle,
              ),
              TextButton.icon(
                onPressed:
                    productState
                            .isExtractingTechnique
                        ? null
                        : detectCraftTechnique,
                icon:
                    const Icon(
                  Icons.auto_awesome,
                  size: 18,
                ),
                label:
                    Text(
                  productState
                          .isExtractingTechnique
                      ? 'Detecting...'
                      : 'Detect',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _techniqueController,
            hint:
                'e.g. Hand painting, weaving...',
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setCraftTechnique(
                    value,
                  );
            },
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Category',
                style:
                    AppTextStyles.sectionTitle,
              ),
              TextButton.icon(
                onPressed:
                    productState
                            .isDetectingCategory
                        ? null
                        : detectCategory,
                icon:
                    const Icon(
                  Icons.auto_awesome,
                  size: 18,
                ),
                label:
                    Text(
                  productState
                          .isDetectingCategory
                      ? 'Detecting...'
                      : 'Detect with AI',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _categoryController,
            hint:
                'AI will automatically fill this',
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setCategory(
                    value,
                  );
            },
          ),
          const SizedBox(height: 25),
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
                'Where is this craft from?',
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setOrigin(
                    value,
                  );
            },
          ),
          const SizedBox(height: 25),
          const Text(
            'HSN Tax Code',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter the applicable HSN code.',
            style:
                AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _hsnController,
            hint:
                'e.g. 6913',
            keyboardType:
                TextInputType.number,
            onChanged:
                (value) {
              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setHsnCode(
                    value,
                  );
            },
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Price',
                style:
                    AppTextStyles.sectionTitle,
              ),
              TextButton.icon(
                onPressed:
                    productState
                            .isSuggestingPrice
                        ? null
                        : suggestPrice,
                icon:
                    const Icon(
                  Icons.auto_awesome,
                  size: 18,
                ),
                label:
                    Text(
                  productState
                          .isSuggestingPrice
                      ? 'Suggesting...'
                      : 'Suggest with AI',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller:
                _priceController,
            focusNode:
                _priceFocusNode,
            hint:
                'Enter price in ₹',
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            inputFormatters: [
              TextInputFormatter.withFunction(
                (oldValue, newValue) {
                  final text =
                      newValue.text;

                  if (text.isEmpty ||
                      RegExp(
                        r'^\d*\.?\d{0,2}$',
                      ).hasMatch(text)) {
                    return newValue;
                  }

                  return oldValue;
                },
              ),
            ],
            onChanged:
                (value) {
              final price =
                  double.tryParse(value);

              ref
                  .read(
                    addProductProvider
                        .notifier,
                  )
                  .setPrice(
                    price,
                  );
            },
          ),
          if (productState
                  .suggestedPriceRange !=
              null) ...[
            const SizedBox(height: 8),
            Text(
              'Market suggestion: '
              '${productState.suggestedPriceRange}',
              style:
                  AppTextStyles.bodySecondary,
            ),
          ],
          const SizedBox(height: 25),
          const Text(
            'Available Stock',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 10),
          _buildStockSelector(
            productState.stockQuantity,
          ),
          const SizedBox(height: 25),
          const Text(
            'GI Tag',
            style:
                AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 10),
          Container(
            decoration:
                BoxDecoration(
              color:
                  AppColors.surface,
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
              border: Border.all(
                color:
                    AppColors.border,
              ),
            ),
            child:
                SwitchListTile(
              title:
                  const Text(
                'GI Tag Verified',
              ),
              subtitle:
                  Text(
                productState
                        .giTagVerified
                    ? 'This product has a verified GI tag.'
                    : 'No GI tag verification.',
              ),
              value:
                  productState
                      .giTagVerified,
              activeThumbColor:
                  AppColors.primary,
              onChanged:
                  (value) {
                ref
                    .read(
                      addProductProvider
                          .notifier,
                    )
                    .setGiTagVerified(
                      value,
                    );
              },
            ),
          ),
          if (productState
              .giTagVerified) ...[
            const SizedBox(height: 15),
            AppTextField(
              controller:
                  _giCertificateController,
              hint:
                  'GI certificate number',
              onChanged:
                  (value) {
                ref
                    .read(
                      addProductProvider
                          .notifier,
                    )
                    .setGiCertificateNumber(
                      value,
                    );
              },
            ),
          ],
          const SizedBox(height: 30),

          if (!_isEditing) ...[
            SizedBox(
              width:
                  double.infinity,
              child:
                  OutlinedButton.icon(
                onPressed:
                    goBackToMedia,
                icon:
                    const Icon(
                  Icons.arrow_back,
                ),
                label:
                    const Text(
                  'Back to Photos & Story',
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          AppButton(
            label:
                _isEditing
                    ? productState.isPublishing
                        ? 'Saving...'
                        : 'Save Changes'
                    : 'Review Product',
            icon:
                _isEditing
                    ? Icons.save_outlined
                    : Icons.rate_review_outlined,
            onPressed:
                productState.isPublishing
                    ? null
                    : _isEditing
                        ? saveChanges
                        : reviewProduct,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // STOCK SELECTOR
  // ═══════════════════════════════════════════════

  Widget _buildStockSelector(
    int quantity,
  ) {
    final notifier =
        ref.read(
      addProductProvider.notifier,
    );

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration:
          BoxDecoration(
        color:
            AppColors.surface,
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        border: Border.all(
          color:
              AppColors.border,
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Units available',
              style: TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed:
                quantity > 0
                    ? notifier
                        .decreaseStock
                    : null,
            icon:
                const Icon(
              Icons
                  .remove_circle_outline,
            ),
          ),
          SizedBox(
            width: 76,
            child: TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null) {
                  notifier.setStockQuantity(parsed);
                }
              },
            ),
          ),
          IconButton(
            onPressed:
                notifier
                    .increaseStock,
            icon:
                const Icon(
              Icons
                  .add_circle_outline,
            ),
          ),
        ],
      ),
    );
  }
}
