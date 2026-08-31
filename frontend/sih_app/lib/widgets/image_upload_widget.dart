import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class ImageUploadWidget extends StatelessWidget {
  final List<File> images;
  final VoidCallback onAddImage;
  final ValueChanged<int> onRemoveImage;

  const ImageUploadWidget({
    super.key,
    required this.images,
    required this.onAddImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...List.generate(
            images.length,
            (index) {
              return Padding(
                padding:
                    const EdgeInsets.only(right: 12),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(18),
                      child: Image.file(
                        images[index],
                        width: 125,
                        height: 125,
                        fit: BoxFit.cover,
                      ),
                    ),

                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () =>
                            onRemoveImage(index),
                        child: Container(
                          padding:
                              const EdgeInsets.all(5),
                          decoration:
                              const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          GestureDetector(
            onTap: onAddImage,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius:
                    BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: const Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add Image',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}