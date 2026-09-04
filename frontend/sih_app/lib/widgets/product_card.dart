import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';
import '../services/product_image_service.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onEdit;
  final Future<void> Function(int quantity) onStockChanged;

  const ProductCard({
    super.key,
    required this.product,
    this.onEdit,
    required this.onStockChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOutOfStock =
        product.stockQuantity <= 0;

    final bool isPublished =
        product.status == 'published';

    final String price =
        '₹${product.price.toStringAsFixed(0)}';

    final String subtitle = [
      if (product.material.isNotEmpty)
        product.material,
      if (product.origin.isNotEmpty)
        product.origin,
    ].join(' • ');

    final String? imagePath =
        product.imageUrls.isNotEmpty
            ? product.imageUrls.first
            : null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 8,
            offset:
                const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior:
          Clip.antiAlias,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // ==========================================================
          // PRODUCT IMAGE
          // ==========================================================

          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.45,
                child: _ProductImage(
                  storagePath:
                      imagePath,
                ),
              ),

              // ======================================================
              // GI / CATEGORY BADGE
              // ======================================================

              if (product.giTagVerified ||
                  product.category.isNotEmpty)
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white.withValues(
                        alpha: 0.92,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        8,
                      ),
                    ),
                    child: Text(
                      product.giTagVerified
                          ? 'GI-TAG'
                          : product.category
                              .toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            product.giTagVerified
                                ? AppColors.primary
                                : AppColors
                                    .textSecondary,
                      ),
                    ),
                  ),
                ),

              // ======================================================
              // MORE BUTTON
              // ======================================================

              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color:
                      Colors.white.withValues(
                    alpha: 0.9,
                  ),
                  shape:
                      const CircleBorder(),
                  child: InkWell(
                    customBorder:
                        const CircleBorder(),
                    onTap: onEdit,
                    child: const Padding(
                      padding:
                          EdgeInsets.all(7),
                      child: Icon(
                        Icons.more_vert,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ==========================================================
          // PRODUCT INFORMATION
          // ==========================================================

          Padding(
            padding:
                const EdgeInsets.fromLTRB(
              14,
              14,
              14,
              12,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  product.name.isEmpty
                      ? 'Untitled Product'
                      : product.name,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color:
                          AppColors
                              .textSecondary,
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  crossAxisAlignment:
                      CrossAxisAlignment.center,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            AppColors.primary,
                      ),
                    ),
                    _StockBadge(
                      quantity:
                          product
                              .stockQuantity,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ====================================================
                // STATUS
                // ====================================================

                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration:
                      BoxDecoration(
                    color: isOutOfStock
                        ? Colors.red
                            .withValues(
                            alpha: 0.06,
                          )
                        : Colors.green
                            .withValues(
                            alpha: 0.06,
                          ),
                    borderRadius:
                        BorderRadius.circular(
                      10,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration:
                            BoxDecoration(
                          shape:
                              BoxShape.circle,
                          color:
                              isOutOfStock
                                  ? Colors.red
                                  : Colors.green,
                        ),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Expanded(
                        child: Text(
                          isOutOfStock
                              ? 'Out of Stock'
                              : isPublished
                                  ? 'Published'
                                  : 'Draft',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w600,
                            color:
                                isOutOfStock
                                    ? Colors.red
                                        .shade700
                                    : isPublished
                                        ? Colors.green
                                            .shade700
                                        : AppColors
                                            .textSecondary,
                          ),
                        ),
                      ),
                      if (!isOutOfStock &&
                          isPublished)
                        const Icon(
                          Icons
                              .check_circle_outline,
                          size: 16,
                          color:
                              Colors.green,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ====================================================
                // EDIT BUTTONS
                // ====================================================

                Row(
                  children: [
                    Expanded(
                      child:
                          OutlinedButton.icon(
                        onPressed:
                            onEdit,
                        icon:
                            const Icon(
                          Icons
                              .edit_outlined,
                          size: 17,
                        ),
                        label:
                            const Text(
                          'Edit Details',
                        ),
                        style:
                            OutlinedButton
                                .styleFrom(
                          foregroundColor:
                              AppColors
                                  .textPrimary,
                          side:
                              const BorderSide(
                            color:
                                AppColors
                                    .border,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child:
                          OutlinedButton.icon(
                        onPressed: () {
                          _showStockDialog(
                            context,
                          );
                        },
                        icon:
                            const Icon(
                          Icons
                              .inventory_2_outlined,
                          size: 17,
                        ),
                        label:
                            const Text(
                          'Edit Stock',
                        ),
                        style:
                            OutlinedButton
                                .styleFrom(
                          foregroundColor:
                              AppColors
                                  .textPrimary,
                          side:
                              const BorderSide(
                            color:
                                AppColors
                                    .border,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // STOCK DIALOG
  // ================================================================

  Future<void> _showStockDialog(
    BuildContext context,
  ) async {
    int quantity =
        product.stockQuantity;
    final quantityController = TextEditingController(
      text: quantity.toString(),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              title:
                  const Text(
                'Edit Stock',
              ),
              content:
                  Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  const Text(
                    'Update the available quantity.',
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    children: [
                      IconButton(
                        onPressed:
                            quantity > 0
                                ? () {
                                    setDialogState(
                                      () {
                                        quantity--;
                                        quantityController.text =
                                            quantity.toString();
                                      },
                                    );
                                  }
                                : null,
                        icon:
                            const Icon(
                          Icons
                              .remove_circle_outline,
                        ),
                      ),

                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            final parsed = int.tryParse(value);
                            if (parsed != null) {
                              quantity = parsed;
                            }
                          },
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          setDialogState(
                            () {
                              quantity++;
                              quantityController.text =
                                  quantity.toString();
                            },
                          );
                        },
                        icon:
                            const Icon(
                          Icons
                              .add_circle_outline,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                    );
                  },
                  child:
                      const Text(
                    'Cancel',
                  ),
                ),
                FilledButton(
                  onPressed: () async {
                    try {
                      await onStockChanged(quantity);

                      if (dialogContext
                          .mounted) {
                        Navigator.pop(
                          dialogContext,
                        );
                      }

                      if (context.mounted) {
                        ScaffoldMessenger
                            .of(
                          context,
                        ).showSnackBar(
                          const SnackBar(
                            content:
                                Text(
                              'Stock updated successfully.',
                            ),
                          ),
                        );
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger
                            .of(
                          context,
                        ).showSnackBar(
                          const SnackBar(
                            content:
                                Text(
                              'Could not update stock.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child:
                      const Text(
                    'Save',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    quantityController.dispose();
  }
}

// ================================================================
// PRODUCT IMAGE
// ================================================================

class _ProductImage
    extends StatelessWidget {
  final String? storagePath;

  const _ProductImage({
    required this.storagePath,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    if (storagePath == null ||
        storagePath!.isEmpty) {
      return const _Placeholder();
    }

    return FutureBuilder<String?>(
      future:
          ProductImageService
              .getSignedUrl(
        storagePath!,
      ),
      builder:
          (
        context,
        snapshot,
      ) {
        if (snapshot
                .connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(
              strokeWidth: 2,
            ),
          );
        }

        final url =
            snapshot.data;

        if (url == null ||
            url.isEmpty) {
          return const _Placeholder();
        }

        return Image.network(
          url,
          width:
              double.infinity,
          height:
              double.infinity,
          fit: BoxFit.cover,
          errorBuilder:
              (
            context,
            error,
            stackTrace,
          ) {
            return const _Placeholder();
          },
        );
      },
    );
  }
}

// ================================================================
// IMAGE PLACEHOLDER
// ================================================================

class _Placeholder
    extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      color:
          AppColors.border,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ================================================================
// STOCK BADGE
// ================================================================

class _StockBadge
    extends StatelessWidget {
  final int quantity;

  const _StockBadge({
    required this.quantity,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool outOfStock =
        quantity <= 0;

    final bool lowStock =
        quantity > 0 &&
        quantity <= 3;

    String text;

    if (outOfStock) {
      text =
          '0 units • Out of stock';
    } else if (lowStock) {
      text =
          '$quantity ready (Low)';
    } else {
      text =
          '$quantity ready';
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration:
          BoxDecoration(
        color: outOfStock
            ? Colors.red
                .withValues(
                alpha: 0.08,
              )
            : lowStock
                ? Colors.orange
                    .withValues(
                    alpha: 0.10,
                  )
                : Colors.green
                    .withValues(
                    alpha: 0.10,
                  ),
        borderRadius:
            BorderRadius.circular(
          14,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight:
              FontWeight.w600,
          color: outOfStock
              ? Colors.red.shade700
              : lowStock
                  ? Colors.orange.shade800
                  : Colors.green.shade700,
        ),
      ),
    );
  }
}
