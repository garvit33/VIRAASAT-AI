import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../providers/add_product_provider.dart';

class ImageUploadWidget extends StatelessWidget {
  final ProductImage? image;
  final VoidCallback onAddImage;
  final VoidCallback onRemoveImage;

  const ImageUploadWidget({
    super.key,
    required this.image,
    required this.onAddImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return OutlinedButton.icon(
        onPressed: onAddImage,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Add product image'),
      );
    }

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(image!.original, height: 190, width: double.infinity, fit: BoxFit.cover),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: IconButton(
            onPressed: onRemoveImage,
            icon: const Icon(Icons.close, color: Colors.white),
            style: IconButton.styleFrom(backgroundColor: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
