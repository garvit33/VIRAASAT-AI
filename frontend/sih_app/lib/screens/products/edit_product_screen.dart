import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';

class EditProductScreen extends ConsumerStatefulWidget {
  final Product product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  ConsumerState<EditProductScreen> createState() =>
      _EditProductScreenState();
}

class _EditProductScreenState
    extends ConsumerState<EditProductScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _storyController;
  late final TextEditingController _originController;
  late final TextEditingController _materialController;
  late final TextEditingController _techniqueController;
  late final TextEditingController _categoryController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _hsnController;
  late final TextEditingController _giCertificateController;

  late bool _giTagVerified;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController =
        TextEditingController(text: product.name);

    _descriptionController =
        TextEditingController(
      text: product.description,
    );

    _storyController =
        TextEditingController(
      text: product.artisanStory,
    );

    _originController =
        TextEditingController(
      text: product.origin,
    );

    _materialController =
        TextEditingController(
      text: product.material,
    );

    _techniqueController =
        TextEditingController(
      text: product.craftTechnique,
    );

    _categoryController =
        TextEditingController(
      text: product.category,
    );

    _priceController =
        TextEditingController(
      text: product.price.toString(),
    );

    _stockController =
        TextEditingController(
      text: product.stockQuantity.toString(),
    );

    _hsnController =
        TextEditingController(
      text: product.hsnCode,
    );

    _giCertificateController =
        TextEditingController(
      text: product.giCertificateNumber,
    );

    _giTagVerified =
        product.giTagVerified;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _storyController.dispose();
    _originController.dispose();
    _materialController.dispose();
    _techniqueController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _hsnController.dispose();
    _giCertificateController.dispose();

    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (_isSaving) return;

    final name =
        _nameController.text.trim();

    if (name.isEmpty) {
      _showError('Product name is required.');
      return;
    }

    final price =
        double.tryParse(
      _priceController.text.trim(),
    );

    if (price == null || price <= 0) {
      _showError('Enter a valid product price.');
      return;
    }

    final stock =
        int.tryParse(
      _stockController.text.trim(),
    );

    if (stock == null || stock < 0) {
      _showError(
        'Enter a valid stock quantity.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedProduct =
          widget.product.copyWith(
        name: name,
        description:
            _descriptionController.text.trim(),
        artisanStory:
            _storyController.text.trim(),
        origin:
            _originController.text.trim(),
        material:
            _materialController.text.trim(),
        craftTechnique:
            _techniqueController.text.trim(),
        category:
            _categoryController.text.trim(),
        price: price,
        stockQuantity: stock,
        hsnCode:
            _hsnController.text.trim(),
        giTagVerified:
            _giTagVerified,
        giCertificateNumber:
            _giCertificateController.text.trim(),
      );

      await ref
          .read(productsProvider.notifier)
          .updateProduct(updatedProduct);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Product updated successfully',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showError(
        'Could not update product.',
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  InputDecoration _decoration(
    String label, {
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: _decoration(
        label,
        hint: hint,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Edit Product',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            14,
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed:
                  _isSaving
                      ? null
                      : _saveProduct,
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    AppColors.primary,
                foregroundColor:
                    Colors.white,
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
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
              'Product Information',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 6),

            const Text(
              'Update the details of your craft product.',
              style:
                  AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 20),

            _field(
              _nameController,
              'Product Name',
              hint:
                  'Enter product name',
            ),

            const SizedBox(height: 14),

            _field(
              _categoryController,
              'Category',
              hint:
                  'e.g. Handicraft',
            ),

            const SizedBox(height: 14),

            _field(
              _descriptionController,
              'Description',
              maxLines: 4,
              hint:
                  'Describe your product',
            ),

            const SizedBox(height: 14),

            _field(
              _storyController,
              'Artisan Story',
              maxLines: 5,
              hint:
                  'Tell the story behind your craft',
            ),

            const SizedBox(height: 28),

            const Text(
              'Craft Details',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 14),

            _field(
              _materialController,
              'Material',
              hint:
                  'e.g. Clay, Cotton, Wood',
            ),

            const SizedBox(height: 14),

            _field(
              _techniqueController,
              'Craft Technique',
              hint:
                  'e.g. Hand painting',
            ),

            const SizedBox(height: 14),

            _field(
              _originController,
              'Origin',
              hint:
                  'Region / State',
            ),

            const SizedBox(height: 28),

            const Text(
              'Pricing & Stock',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _field(
                    _priceController,
                    'Price',
                    keyboardType:
                        const TextInputType
                            .numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _field(
                    _stockController,
                    'Stock Quantity',
                    keyboardType:
                        TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            _field(
              _hsnController,
              'HSN Code',
              keyboardType:
                  TextInputType.number,
            ),

            const SizedBox(height: 28),

            const Text(
              'GI Certification',
              style:
                  AppTextStyles.sectionTitle,
            ),

            const SizedBox(height: 8),

            SwitchListTile(
              contentPadding:
                  EdgeInsets.zero,
              title: const Text(
                'GI Tag Verified',
                style: TextStyle(
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              subtitle: Text(
                _giTagVerified
                    ? 'This product has a verified GI tag.'
                    : 'This product is not marked as GI verified.',
                style:
                    AppTextStyles.bodySecondary,
              ),
              value: _giTagVerified,
              activeThumbColor:
                  AppColors.primary,
              onChanged: (value) {
                setState(() {
                  _giTagVerified =
                      value;
                });
              },
            ),

            const SizedBox(height: 10),

            _field(
              _giCertificateController,
              'GI Certificate Number',
              hint:
                  'Enter certificate number',
            ),

            const SizedBox(height: 30),

            // --------------------------------------------------------
            // EXISTING IMAGE INFO
            // --------------------------------------------------------

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:
                    AppColors.primaryLight,
                borderRadius:
                    BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.image_outlined,
                    color:
                        AppColors.primary,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      '${widget.product.imageUrls.length} product image${widget.product.imageUrls.length == 1 ? '' : 's'} currently attached.',
                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}