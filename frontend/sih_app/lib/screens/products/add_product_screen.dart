import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/product.dart';
import '../../providers/add_product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/voice_input_widget.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final Product? product;

  const AddProductScreen({super.key, this.product});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  int _step = 0;
  final _titleController = TextEditingController();
  final _hintController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _materialController = TextEditingController();
  final _techniqueController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  final _languages = const [
    'Hindi',
    'English',
    'Bengali',
    'Gujarati',
    'Marathi',
    'Tamil',
    'Telugu',
    'Rajasthani',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(addProductProvider.notifier);
      if (widget.product != null) {
        notifier.loadExistingProduct(widget.product!);
        _sync(ref.read(addProductProvider));
        setState(() => _step = 1);
      } else {
        notifier.reset();
        _sync(ref.read(addProductProvider));
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _hintController.dispose();
    _descriptionController.dispose();
    _materialController.dispose();
    _techniqueController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null || !mounted) return;
    ref.read(addProductProvider.notifier).replaceImage(File(picked.path));
  }

  Future<void> _generate() async {
    final user = ref.read(authProvider).user;
    await ref.read(addProductProvider.notifier).generateCatalogListing(
      artisanName: user?.name ?? '',
    );
    if (!mounted) return;
    final state = ref.read(addProductProvider);
    if (state.errorMessage != null) {
      _message(state.errorMessage!);
    } else {
      _sync(state);
      setState(() => _step = 1);
    }
  }

  void _sync(AddProductState state) {
    _setText(_titleController, state.name);
    _setText(_descriptionController, state.description);
    _setText(_materialController, state.material);
    _setText(_techniqueController, state.craftTechnique);
    _setText(_categoryController, state.category);
    _setText(_locationController, state.origin);
    _setText(_priceController, state.price?.toStringAsFixed(0) ?? '');
    _setText(_stockController, state.stockQuantity.toString());
  }

  void _setText(TextEditingController controller, String value) {
    if (controller.text != value) controller.text = value;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _applyFields() {
    final notifier = ref.read(addProductProvider.notifier);
    notifier.setName(_titleController.text);
    notifier.setDescription(_descriptionController.text);
    notifier.setMaterial(_materialController.text);
    notifier.setCraftTechnique(_techniqueController.text);
    notifier.setCategory(_categoryController.text);
    notifier.setOrigin(_locationController.text);
    notifier.setPrice(double.tryParse(_priceController.text.trim()));
    notifier.setStockQuantity(int.tryParse(_stockController.text.trim()) ?? 0);
  }

  Future<void> _save() async {
    _applyFields();
    final user = ref.read(authProvider).user;
    if (user == null) {
      _message('Your session has expired. Please sign in again.');
      return;
    }
    final ok = await ref.read(addProductProvider.notifier).saveProduct(
      artisanId: widget.product?.artisanId ?? user.id,
      artisanName: user.name,
    );
    if (!mounted) return;
    final error = ref.read(addProductProvider).errorMessage;
    if (ok) {
      _message(widget.product == null
          ? 'Product saved as draft.'
          : 'Product updated successfully.');
      context.go('/artisan/products');
    } else if (error != null) {
      _message(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addProductProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.product == null ? 'Add Product' : 'Edit Product')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Row(
              children: [
                _stepIndicator(1, 'Media', _step == 0),
                _stepLine(_step > 0),
                _stepIndicator(2, 'Details', _step == 1),
                _stepLine(false),
                _stepIndicator(3, 'Review', false),
                _stepLine(false),
                _stepIndicator(4, 'Publish', false),
              ],
            ),
            const SizedBox(height: 24),
            if (_step == 0) _buildInputStep(state) else _buildDetailsStep(state),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.isAutoFilling || state.isPublishing
                        ? null
                        : () {
            if (_step == 0) {
              if (state.image == null) {
                _message('Add a product image first.');
              } else {
                setState(() => _step = 1);
              }
            } else {
              _save();
            }
                          },
                    child: Text(_step == 0 ? 'Continue' : 'Save Draft'),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () {
                    if (_step == 0) {
                      context.pop();
                    } else {
                      setState(() => _step = 0);
                    }
                  },
                  child: const Text('Back'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepIndicator(int number, String label, bool active) {
    return SizedBox(
      width: 54,
      child: Column(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: active ? AppColors.primary : AppColors.primaryLight,
          child: Text(
            '$number',
            style: TextStyle(
              color: active ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: active ? AppColors.primary : AppColors.textSecondary)),
      ],
      ),
    );
  }

  Widget _stepLine(bool active) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: active ? AppColors.primary : AppColors.border,
      ),
    );
  }

  Widget _buildInputStep(AddProductState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tell us about your craft', style: AppTextStyles.heading),
        const SizedBox(height: 6),
        const Text(
          'Add a product photo and optionally tell Viraasat AI more about your craft.',
          style: AppTextStyles.bodySecondary,
        ),
        const SizedBox(height: 28),
        const Text('Product Image *', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 6),
        const Text(
          'Add one clear photo of your craft. Your image stays on this device until you save the product.',
          style: AppTextStyles.bodySecondary,
        ),
        const SizedBox(height: 10),
        if (state.image != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(state.image!.original, height: 190, width: double.infinity, fit: BoxFit.cover),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  onPressed: () => ref.read(addProductProvider.notifier).removeImage(),
                  icon: const Icon(Icons.close, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                ),
              ),
            ],
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Choose one image'),
            ),
          ),
        if (state.image != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(onPressed: _pickImage, icon: const Icon(Icons.refresh), label: const Text('Replace image')),
        ],
        const SizedBox(height: 30),
        const Text('Product Hint', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 8),
        const Text(
          'Optional. Tell AI anything important about the craft, material, story or style.',
          style: AppTextStyles.bodySecondary,
        ),
        const SizedBox(height: 10),
        AppTextField(
          controller: _hintController,
          hint: 'Optional details about the craft, material, or story',
          maxLines: 4,
          onChanged: ref.read(addProductProvider.notifier).setArtisanStory,
        ),
        const SizedBox(height: 30),
        const Text('Voice Description', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 8),
        const Text(
          'Optional. Speak naturally in your own language about the product.',
          style: AppTextStyles.bodySecondary,
        ),
        const SizedBox(height: 12),
        VoiceInputWidget(
          language: state.selectedLanguage,
          languages: _languages,
          onLanguageChanged: ref.read(addProductProvider.notifier).setLanguage,
          onAudioRecorded: (file) => ref.read(addProductProvider.notifier).setAudioFile(file),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: state.isAutoFilling ? null : _generate,
            icon: state.isAutoFilling
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome),
            label: Text(state.isAutoFilling ? 'Generating...' : 'Generate with Viraasat AI'),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsStep(AddProductState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Review your generated listing', style: AppTextStyles.heading),
        const SizedBox(height: 6),
        const Text(
          'Edit any suggestion before saving your product as a draft.',
          style: AppTextStyles.bodySecondary,
        ),
        const SizedBox(height: 24),
        if (state.aiConfidence != null || state.aiWarnings.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: Text(state.aiConfidence == null ? 'AI suggestions' : 'AI confidence: ${(state.aiConfidence! * 100).toStringAsFixed(0)}%'),
              subtitle: state.aiWarnings.isEmpty ? null : Text(state.aiWarnings.join('\n')),
            ),
          ),
        AppTextField(controller: _titleController, hint: 'Product title', onChanged: ref.read(addProductProvider.notifier).setName),
        const SizedBox(height: 12),
        AppTextField(controller: _descriptionController, hint: 'Description', maxLines: 5, onChanged: ref.read(addProductProvider.notifier).setDescription),
        const SizedBox(height: 12),
        AppTextField(controller: _materialController, hint: 'Primary material', onChanged: ref.read(addProductProvider.notifier).setMaterial),
        const SizedBox(height: 12),
        AppTextField(controller: _techniqueController, hint: 'Craft technique', onChanged: ref.read(addProductProvider.notifier).setCraftTechnique),
        const SizedBox(height: 12),
        AppTextField(controller: _categoryController, hint: 'Category', onChanged: ref.read(addProductProvider.notifier).setCategory),
        const SizedBox(height: 12),
        AppTextField(controller: _locationController, hint: 'Artisan location', onChanged: ref.read(addProductProvider.notifier).setOrigin),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: AppTextField(controller: _priceController, hint: 'Price (INR)', keyboardType: TextInputType.number, onChanged: (value) => ref.read(addProductProvider.notifier).setPrice(double.tryParse(value)))),
            const SizedBox(width: 12),
            Expanded(child: AppTextField(controller: _stockController, hint: 'Stock', keyboardType: TextInputType.number, onChanged: (value) => ref.read(addProductProvider.notifier).setStockQuantity(int.tryParse(value) ?? 0))),
          ],
        ),
      ],
    );
  }
}
