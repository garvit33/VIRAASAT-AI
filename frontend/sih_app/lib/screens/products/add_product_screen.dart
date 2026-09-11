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
  final _descriptionController = TextEditingController();
  final _hintController = TextEditingController();
  final _materialController = TextEditingController();
  final _techniqueController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _secondaryMaterialsController = TextEditingController();
  final _tagsController = TextEditingController();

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
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hintController.dispose();
    _materialController.dispose();
    _techniqueController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _secondaryMaterialsController.dispose();
    _tagsController.dispose();

    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (picked == null || !mounted) return;

    ref
        .read(addProductProvider.notifier)
        .replaceImage(File(picked.path));
  }

  Future<void> _generate() async {
    final state = ref.read(addProductProvider);

    if (state.image == null) {
      _message('Add a product image first.');
      return;
    }

    final user = ref.read(authProvider).user;

    await ref.read(addProductProvider.notifier).generateCatalogListing(
          artisanName: user?.name ?? '',
        );

    if (!mounted) return;

    final updated = ref.read(addProductProvider);

    if (updated.errorMessage != null) {
      _message(updated.errorMessage!);
      return;
    }

    _sync(updated);

    setState(() => _step = 1);
  }

  void _sync(AddProductState state) {
    _setText(_titleController, state.name);
    _setText(_descriptionController, state.description);
    _setText(_hintController, state.artisanStory);
    _setText(_materialController, state.material);
    _setText(_techniqueController, state.craftTechnique);
    _setText(_categoryController, state.category);
    _setText(_locationController, state.origin);
    _setText(
      _priceController,
      state.price?.toStringAsFixed(0) ?? '',
    );
    _setText(
      _stockController,
      state.stockQuantity.toString(),
    );
    _setText(
      _secondaryMaterialsController,
      state.secondaryMaterials.join(', '),
    );
    _setText(
      _tagsController,
      state.tags.join(', '),
    );
  }

  void _setText(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.text = value;
    }
  }

  void _applyFields() {
    final notifier = ref.read(addProductProvider.notifier);

    notifier.setName(_titleController.text.trim());
    notifier.setDescription(_descriptionController.text.trim());
    notifier.setMaterial(_materialController.text.trim());
    notifier.setCraftTechnique(_techniqueController.text.trim());
    notifier.setCategory(_categoryController.text.trim());
    notifier.setOrigin(_locationController.text.trim());
    notifier.setPrice(
      double.tryParse(_priceController.text.trim()),
    );
    notifier.setStockQuantity(
      int.tryParse(_stockController.text.trim()) ?? 0,
    );

    notifier.setSecondaryMaterials(
      _secondaryMaterialsController.text
          .split(',')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(),
    );

    notifier.setTags(
      _tagsController.text
          .split(',')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(),
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
        ),
      );
  }

  void _review() {
    _applyFields();

    final state = ref.read(addProductProvider);

    if (state.name.trim().isEmpty) {
      _message('Please enter a product title.');
      return;
    }

    if (state.description.trim().length < 10) {
      _message(
        'Please enter a description of at least 10 characters.',
      );
      return;
    }

    if (state.category.trim().isEmpty) {
      _message('Please enter a category.');
      return;
    }

    if (state.material.trim().isEmpty) {
      _message('Please enter the primary material.');
      return;
    }

    if (state.price == null || state.price! <= 0) {
      _message('Please enter a valid price.');
      return;
    }

    context.push('/artisan/products/review');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addProductProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Add Product' : 'Edit Product',
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            16,
            20,
            32,
          ),
          children: [
            _steps(),

            const SizedBox(height: 24),

            if (_step == 0)
              _buildInputStep(state)
            else
              _buildDetailsStep(state),

            const SizedBox(height: 24),

            if (_step == 0)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed:
                      state.isAutoFilling ? null : _generate,
                  icon: state.isAutoFilling
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.auto_awesome,
                        ),
                  label: Text(
                    state.isAutoFilling
                        ? 'Creating your listing...'
                        : 'Generate with Viraasat AI',
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          state.isPublishing ? null : _review,
                      child: const Text(
                        'Review Product',
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  TextButton(
                    onPressed: () {
                      setState(() => _step = 0);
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

  Widget _steps() {
    return Row(
      children: [
        _stepItem(
          '1',
          'Create',
          _step == 0,
        ),

        _line(_step > 0),

        _stepItem(
          '2',
          'Edit',
          _step == 1,
        ),

        _line(false),

        _stepItem(
          '3',
          'Review',
          false,
        ),

        _line(false),

        _stepItem(
          '4',
          'Publish',
          false,
        ),
      ],
    );
  }

  Widget _stepItem(
    String number,
    String label,
    bool active,
  ) {
    return SizedBox(
      width: 52,
      child: Column(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: active
                ? AppColors.primary
                : AppColors.primaryLight,
            child: Text(
              number,
              style: TextStyle(
                color: active
                    ? Colors.white
                    : AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(bool active) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(
          horizontal: 5,
        ),
        color: active
            ? AppColors.primary
            : AppColors.border,
      ),
    );
  }

  Widget _buildInputStep(AddProductState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Create a product listing',
          style: AppTextStyles.heading,
        ),

        const SizedBox(height: 6),

        const Text(
          'Give Viraasat AI one clear photo and any extra context. '
          'It will create the listing for you.',
          style: AppTextStyles.bodySecondary,
        ),

        const SizedBox(height: 22),

        _sectionLabel(
          'Product photo',
          required: true,
        ),

        const SizedBox(height: 8),

        if (state.image != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  state.image!.original,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  onPressed: () {
                    ref
                        .read(addProductProvider.notifier)
                        .removeImage();
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          )
        else
          _uploadBox(),

        if (state.image != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.refresh),
              label: const Text('Replace photo'),
            ),
          ),

        const SizedBox(height: 18),

        _sectionLabel('Quick hint'),

        const SizedBox(height: 6),

        _inputCard(
          icon: Icons.edit_note_rounded,
          title: 'Anything AI should know?',
          child: AppTextField(
            controller: _hintController,
            hint:
                'Material, style, region, story, or anything important...',
            maxLines: 4,
            onChanged: ref
                .read(addProductProvider.notifier)
                .setArtisanStory,
          ),
        ),

        const SizedBox(height: 14),

        _sectionLabel('Voice story'),

        const SizedBox(height: 6),

        _inputCard(
          icon: Icons.mic_none_rounded,
          title: 'Speak in your own language',
          child: VoiceInputWidget(
            language: state.selectedLanguage,
            languages: _languages,
            onLanguageChanged: ref
                .read(addProductProvider.notifier)
                .setLanguage,
            onAudioRecorded: ref
                .read(addProductProvider.notifier)
                .setAudioFile,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Photo is required. Hint and voice are optional.',
          style: AppTextStyles.bodySecondary,
        ),
      ],
    );
  }

  Widget _uploadBox() {
    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        height: 190,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 42,
            ),

            SizedBox(height: 10),

            Text(
              'Add one clear product photo',
            ),

            SizedBox(height: 4),

            Text(
              'Tap to choose from gallery',
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(
    String text, {
    bool required = false,
  }) {
    return Row(
      children: [
        Text(
          text,
          style: AppTextStyles.sectionTitle,
        ),

        if (required)
          const Text(
            ' *',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }

  Widget _inputCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: AppColors.primary,
              ),

              const SizedBox(width: 8),

              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          child,
        ],
      ),
    );
  }

  Widget _buildDetailsStep(
    AddProductState state,
  ) {
    final hasVoice = state.audioFile != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AI-generated listing',
          style: AppTextStyles.heading,
        ),

        const SizedBox(height: 6),

        const Text(
          'Review the AI result, refine the details, and make the listing yours.',
          style: AppTextStyles.bodySecondary,
        ),

        const SizedBox(height: 18),

        _buildMediaSummary(state, hasVoice),

        const SizedBox(height: 16),

        if (state.aiConfidence != null ||
            state.aiWarnings.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.aiConfidence == null
                            ? 'AI listing generated'
                            : 'AI confidence: '
                                '${(state.aiConfidence! * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (state.aiWarnings.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          state.aiWarnings.join(' • '),
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 18),

        _inputCard(
          icon: Icons.edit_outlined,
          title: 'Basic listing details',
          child: Column(
            children: [
              AppTextField(
                controller: _titleController,
                hint: 'Product title',
                onChanged:
                    ref.read(addProductProvider.notifier).setName,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _descriptionController,
                hint: 'Product description',
                maxLines: 5,
                onChanged: ref
                    .read(addProductProvider.notifier)
                    .setDescription,
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _inputCard(
          icon: Icons.handyman_outlined,
          title: 'Craft details',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _categoryController,
                      hint: 'Category',
                      onChanged: ref
                          .read(addProductProvider.notifier)
                          .setCategory,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _materialController,
                      hint: 'Primary material',
                      onChanged: ref
                          .read(addProductProvider.notifier)
                          .setMaterial,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _techniqueController,
                      hint: 'Craft technique',
                      onChanged: ref
                          .read(addProductProvider.notifier)
                          .setCraftTechnique,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _locationController,
                      hint: 'Origin / location',
                      onChanged: ref
                          .read(addProductProvider.notifier)
                          .setOrigin,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _secondaryMaterialsController,
                hint: 'Secondary materials (comma separated)',
                onChanged: (value) {
                  ref.read(addProductProvider.notifier).setSecondaryMaterials(
                        value
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList(),
                      );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _inputCard(
          icon: Icons.sell_outlined,
          title: 'Pricing & inventory',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _priceController,
                      hint: 'Selling price (₹)',
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        ref
                            .read(addProductProvider.notifier)
                            .setPrice(double.tryParse(value));
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _stockController,
                      hint: 'Available stock',
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        ref
                            .read(addProductProvider.notifier)
                            .setStockQuantity(
                              int.tryParse(value) ?? 0,
                            );
                      },
                    ),
                  ),
                ],
              ),
              if (state.suggestedPriceRange != null) ...[
                const SizedBox(height: 10),
                _detailRow(
                  Icons.insights_outlined,
                  'AI market range',
                  state.suggestedPriceRange!,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        _inputCard(
          icon: Icons.local_offer_outlined,
          title: 'Discovery',
          child: Column(
            children: [
              AppTextField(
                controller: _tagsController,
                hint: 'Tags (comma separated)',
                onChanged: (value) {
                  ref.read(addProductProvider.notifier).setTags(
                        value
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList(),
                      );
                },
              ),
              const SizedBox(height: 10),
              _detailRow(
                Icons.translate_outlined,
                'Listing language',
                state.selectedLanguage,
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _inputCard(
          icon: Icons.record_voice_over_outlined,
          title: 'AI voice & translation',
          child: Column(
            children: [
              _detailRow(
                Icons.mic_outlined,
                'Voice input',
                hasVoice
                    ? (state.audioDuration == null
                        ? 'Attached'
                        : 'Attached • ${state.audioDuration}')
                    : 'Not attached',
              ),
              if ((state.transcript ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                _detailRow(
                  Icons.subtitles_outlined,
                  'Transcript',
                  state.transcript!.trim(),
                ),
              ],
              if ((state.localDescription ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                _detailRow(
                  Icons.language_outlined,
                  'Local description',
                  state.localDescription!.trim(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMediaSummary(
    AddProductState state,
    bool hasVoice,
  ) {
    return Row(
      children: [
        Expanded(
          child: _mediaStatusCard(
            icon: Icons.image_outlined,
            title: 'Product photo',
            value: state.image != null ? 'Ready' : 'Missing',
            ready: state.image != null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _mediaStatusCard(
            icon: Icons.mic_none_outlined,
            title: 'Voice story',
            value: hasVoice ? 'Ready' : 'Optional',
            ready: hasVoice,
          ),
        ),
      ],
    );
  }

  Widget _mediaStatusCard({
    required IconData icon,
    required String title,
    required String value,
    required bool ready,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ready
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: ready
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySecondary,
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    height: 1.3,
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