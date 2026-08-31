import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../providers/add_product_provider.dart';

class ImageUploadWidget extends StatelessWidget {
  final List<ProductImage> images;
  final VoidCallback onAddImage;
  final ValueChanged<int> onRemoveImage;
  final ValueChanged<int> onEnhanceImage;
  final ValueChanged<int> onUseOriginal;
  final ValueChanged<int> onUseEnhanced;

  const ImageUploadWidget({
    super.key,
    required this.images,
    required this.onAddImage,
    required this.onRemoveImage,
    required this.onEnhanceImage,
    required this.onUseOriginal,
    required this.onUseEnhanced,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 205,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...List.generate(
            images.length,
            (index) {
              return Padding(
                padding:
                    const EdgeInsets.only(right: 12),
                child: _ImageCard(
                  image: images[index],
                  onRemove: () =>
                      onRemoveImage(index),
                  onEnhance: () =>
                      onEnhanceImage(index),
                  onUseOriginal: () =>
                      onUseOriginal(index),
                  onUseEnhanced: () =>
                      onUseEnhanced(index),
                ),
              );
            },
          ),

          // ADD IMAGE

          GestureDetector(
            onTap: onAddImage,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color:
                    AppColors.primaryLight,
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
                    Icons
                        .add_photo_alternate_outlined,
                    size: 32,
                    color:
                        AppColors.primary,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add Image',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w600,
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

class _ImageCard extends StatelessWidget {
  final ProductImage image;
  final VoidCallback onRemove;
  final VoidCallback onEnhance;
  final VoidCallback onUseOriginal;
  final VoidCallback onUseEnhanced;

  const _ImageCard({
    required this.image,
    required this.onRemove,
    required this.onEnhance,
    required this.onUseOriginal,
    required this.onUseEnhanced,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 155,
      child: Column(
        children: [
          SizedBox(
            width: 125,
            height: 125,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(18),
                  child: _buildImage(),
                ),

                // REMOVE

                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      padding:
                          const EdgeInsets.all(5),
                      decoration:
                          const BoxDecoration(
                        color: Colors.black54,
                        shape:
                            BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),

                // PROCESSING

                if (image.status ==
                    ImageProcessingStatus
                        .processing)
                  Positioned.fill(
                    child: Container(
                      decoration:
                          BoxDecoration(
                        color: Colors.black45,
                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 26,
                            height: 26,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Enhancing...',
                            style: TextStyle(
                              color:
                                  Colors.white,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ENHANCED BADGE

                if (image.status ==
                        ImageProcessingStatus
                            .completed &&
                    image.selectedSource ==
                        ProductImageSource
                            .enhanced)
                  Positioned(
                    left: 7,
                    bottom: 7,
                    child: Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration:
                          BoxDecoration(
                        color: Colors.black54,
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 13,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Using enhanced',
                            style: TextStyle(
                              color:
                                  Colors.white,
                              fontSize: 10,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 7),

          // ACTION

          _buildAction(),
        ],
      ),
    );
  }

  Widget _buildAction() {
    if (image.status ==
        ImageProcessingStatus.processing) {
      return const SizedBox(
        height: 36,
        child: Center(
          child: Text(
            'Processing image...',
            style: TextStyle(
              fontSize: 11,
            ),
          ),
        ),
      );
    }

    if (image.status ==
        ImageProcessingStatus.error) {
      return SizedBox(
        height: 36,
        child: TextButton.icon(
          onPressed: onEnhance,
          icon: const Icon(
            Icons.refresh,
            size: 16,
          ),
          label: const Text('Retry'),
        ),
      );
    }

    if (image.status ==
            ImageProcessingStatus.completed &&
        image.processedUrl != null) {
      return PopupMenuButton<ProductImageSource>(
        onSelected: (source) {
          if (source ==
              ProductImageSource.enhanced) {
            onUseEnhanced();
          } else {
            onUseOriginal();
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: ProductImageSource.enhanced,
            child: Text('Use enhanced'),
          ),
          PopupMenuItem(
            value: ProductImageSource.original,
            child: Text('Use original'),
          ),
        ],
        child: const Text(
          'Choose image version',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      );
    }

    return TextButton.icon(
      onPressed: onEnhance,
      icon: const Icon(
        Icons.auto_awesome,
        size: 16,
      ),
      label: const Text(
        'Enhance Image',
      ),
    );
  }

  Widget _buildImage() {
    if (image.selectedSource ==
            ProductImageSource.enhanced &&
        image.processedUrl != null) {
      return Image.network(
        image.processedUrl!,
        width: 125,
        height: 125,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return _originalImage();
        },
      );
    }

    return _originalImage();
  }

  Widget _originalImage() {
    return Image.file(
      image.original,
      width: 125,
      height: 125,
      fit: BoxFit.cover,
    );
  }
}