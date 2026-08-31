import 'dart:io';

import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class ImageUploadWidget extends StatelessWidget {
  final File? image;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const ImageUploadWidget({
    super.key,
    required this.image,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: image == null ? onTap : null,

      child: Container(
        height: 190,
        width: double.infinity,

        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.border,
          ),
        ),

        child: image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 45,
                    color: AppColors.primary,
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Upload product image',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Tap to choose an image',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              )

            : Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),

                    child: Image.file(
                      image!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  Positioned(
                    top: 8,
                    right: 8,

                    child: CircleAvatar(
                      backgroundColor: Colors.white,

                      child: IconButton(
                        onPressed: onRemove,
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}