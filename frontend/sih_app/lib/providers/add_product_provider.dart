import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sih_app/core/utils/product_id_generator.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../providers/storage_provider.dart';

enum ImageProcessingStatus {
  local,
  processing,
  completed,
  error,
}

enum ProductImageSource {
  original,
  enhanced,
}

class ProductImage {
  final File original;
  final String? storagePath;
  final String? processedUrl;
  final ImageProcessingStatus status;
  final ProductImageSource selectedSource;

  const ProductImage({
    required this.original,
    this.storagePath,
    this.processedUrl,
    this.status = ImageProcessingStatus.local,
    this.selectedSource = ProductImageSource.original,
  });

  ProductImage copyWith({
    File? original,
    String? storagePath,
    String? processedUrl,
    ImageProcessingStatus? status,
    ProductImageSource? selectedSource,
  }) {
    return ProductImage(
      original: original ?? this.original,
      storagePath: storagePath ?? this.storagePath,
      processedUrl: processedUrl ?? this.processedUrl,
      status: status ?? this.status,
      selectedSource:
          selectedSource ?? this.selectedSource,
    );
  }
}

class AddProductState {
  final String? productId;

  final List<ProductImage> images;

  final String? audioStoragePath;
  final String? audioDuration;

  final String selectedLanguage;
  final String artisanStory;

  final String name;
  final String description;
  final String category;
  final String craftTechnique;
  final String material;
  final String origin;

  final String hsnCode;

  final double? price;
  final int stockQuantity;

  final bool giTagVerified;
  final String giCertificateNumber;

  final bool isGeneratingDescription;
  final bool isSuggestingPrice;
  final bool isDetectingCategory;
  final bool isExtractingTechnique;
  final bool isAutoFilling;

  final String? suggestedPrice;
  final String? suggestedPriceRange;

  final bool isListening;
  final bool isPublishing;

  final String? errorMessage;

  const AddProductState({
    this.productId,
    this.images = const [],
    this.audioStoragePath,
    this.audioDuration,
    this.selectedLanguage = 'Hindi',
    this.artisanStory = '',
    this.name = '',
    this.description = '',
    this.category = '',
    this.craftTechnique = '',
    this.material = '',
    this.origin = '',
    this.hsnCode = '',
    this.price,
    this.stockQuantity = 0,
    this.giTagVerified = false,
    this.giCertificateNumber = '',
    this.isGeneratingDescription = false,
    this.isSuggestingPrice = false,
    this.isDetectingCategory = false,
    this.isExtractingTechnique = false,
    this.isAutoFilling = false,
    this.suggestedPrice,
    this.suggestedPriceRange,
    this.isListening = false,
    this.isPublishing = false,
    this.errorMessage,
  });

  AddProductState copyWith({
    String? productId,
    List<ProductImage>? images,
    String? audioStoragePath,
    String? audioDuration,
    String? selectedLanguage,
    String? artisanStory,
    String? name,
    String? description,
    String? category,
    String? craftTechnique,
    String? material,
    String? origin,
    String? hsnCode,
    double? price,
    int? stockQuantity,
    bool? giTagVerified,
    String? giCertificateNumber,
    bool? isGeneratingDescription,
    bool? isSuggestingPrice,
    bool? isDetectingCategory,
    bool? isExtractingTechnique,
    bool? isAutoFilling,
    String? suggestedPrice,
    String? suggestedPriceRange,
    bool? isListening,
    bool? isPublishing,
    String? errorMessage,
    bool clearError = false,
    bool clearSuggestedPrice = false,
    bool clearSuggestedPriceRange = false,
  }) {
    return AddProductState(
      productId: productId ?? this.productId,
      images: images ?? this.images,
      audioStoragePath:
          audioStoragePath ?? this.audioStoragePath,
      audioDuration:
          audioDuration ?? this.audioDuration,
      selectedLanguage:
          selectedLanguage ?? this.selectedLanguage,
      artisanStory:
          artisanStory ?? this.artisanStory,
      name: name ?? this.name,
      description:
          description ?? this.description,
      category:
          category ?? this.category,
      craftTechnique:
          craftTechnique ?? this.craftTechnique,
      material:
          material ?? this.material,
      origin:
          origin ?? this.origin,
      hsnCode:
          hsnCode ?? this.hsnCode,
      price:
          price ?? this.price,
      stockQuantity:
          stockQuantity ?? this.stockQuantity,
      giTagVerified:
          giTagVerified ?? this.giTagVerified,
      giCertificateNumber:
          giCertificateNumber ?? this.giCertificateNumber,
      isGeneratingDescription:
          isGeneratingDescription ??
              this.isGeneratingDescription,
      isSuggestingPrice:
          isSuggestingPrice ??
              this.isSuggestingPrice,
      isDetectingCategory:
          isDetectingCategory ??
              this.isDetectingCategory,
      isExtractingTechnique:
          isExtractingTechnique ??
              this.isExtractingTechnique,
      isAutoFilling:
          isAutoFilling ??
              this.isAutoFilling,
      suggestedPrice:
          clearSuggestedPrice
              ? null
              : suggestedPrice ??
                  this.suggestedPrice,
      suggestedPriceRange:
          clearSuggestedPriceRange
              ? null
              : suggestedPriceRange ??
                  this.suggestedPriceRange,
      isListening:
          isListening ?? this.isListening,
      isPublishing:
          isPublishing ?? this.isPublishing,
      errorMessage:
          clearError
              ? null
              : errorMessage ??
                  this.errorMessage,
    );
  }
}

class AddProductNotifier
    extends Notifier<AddProductState> {
  @override
  AddProductState build() {
    return const AddProductState();
  }

  // ═══════════════════════════════════════════════
  // LOAD EXISTING PRODUCT FOR EDIT MODE
  // ═══════════════════════════════════════════════

  void loadExistingProduct(Product product) {
    state = AddProductState(
      productId: product.id,
      images: const [],
      selectedLanguage: product.language,
      artisanStory: product.artisanStory,
      name: product.name,
      description: product.description,
      category: product.category,
      craftTechnique: product.craftTechnique,
      material: product.material,
      origin: product.origin,
      hsnCode: product.hsnCode,
      price: product.price,
      stockQuantity: product.stockQuantity,
      giTagVerified: product.giTagVerified,
      giCertificateNumber:
          product.giCertificateNumber,
    );
  }

  // ═══════════════════════════════════════════════
  // PRODUCT ID
  // ═══════════════════════════════════════════════

  void ensureProductId() {
    if (state.productId != null) {
      return;
    }

    state = state.copyWith(
      productId: ProductIdGenerator.generate(),
    );
  }

  // ═══════════════════════════════════════════════
  // IMAGES
  // ═══════════════════════════════════════════════

  void addImage(File image) {
    if (state.images.length >= 5) {
      setError('You can add up to 5 photos.');
      return;
    }

    ensureProductId();

    state = state.copyWith(
      images: [
        ...state.images,
        ProductImage(original: image),
      ],
      clearError: true,
    );
  }

  void removeImage(int index) {
    final images =
        List<ProductImage>.from(state.images);

    if (index < 0 ||
        index >= images.length) {
      return;
    }

    images.removeAt(index);

    state = state.copyWith(
      images: images,
    );
  }

  Future<void> uploadImage(int index) async {
    ensureProductId();

    final images =
        List<ProductImage>.from(state.images);

    if (index < 0 ||
        index >= images.length) {
      return;
    }

    try {
      state = state.copyWith(
        clearError: true,
      );

      final image = images[index];

      final repository =
          ref.read(storageRepositoryProvider);

      final storagePath =
          await repository.uploadProductImage(
        file: image.original,
        productId: state.productId!,
      );

      images[index] = image.copyWith(
        storagePath: storagePath,
      );

      state = state.copyWith(
        images: images,
      );
    } catch (error) {
      setError(error.toString());
    }
  }

  // ═══════════════════════════════════════════════
  // IMAGE PROCESSING
  // ═══════════════════════════════════════════════

  void setImageProcessing(
    int index,
    ImageProcessingStatus status,
  ) {
    final images =
        List<ProductImage>.from(state.images);

    if (index < 0 ||
        index >= images.length) {
      return;
    }

    images[index] =
        images[index].copyWith(
      status: status,
    );

    state = state.copyWith(
      images: images,
    );
  }

  void setProcessedImage(
    int index,
    String processedUrl,
  ) {
    final images =
        List<ProductImage>.from(state.images);

    if (index < 0 ||
        index >= images.length) {
      return;
    }

    images[index] =
        images[index].copyWith(
      processedUrl: processedUrl,
      status:
          ImageProcessingStatus.completed,
    );

    state = state.copyWith(
      images: images,
    );
  }

  void useOriginalImage(int index) {
    _setImageSource(
      index,
      ProductImageSource.original,
    );
  }

  void useEnhancedImage(int index) {
    _setImageSource(
      index,
      ProductImageSource.enhanced,
    );
  }

  void _setImageSource(
    int index,
    ProductImageSource source,
  ) {
    final images =
        List<ProductImage>.from(state.images);

    if (index < 0 ||
        index >= images.length) {
      return;
    }

    images[index] =
        images[index].copyWith(
      selectedSource: source,
    );

    state = state.copyWith(
      images: images,
    );
  }

  // ═══════════════════════════════════════════════
  // AUDIO
  // ═══════════════════════════════════════════════

  Future<String?> uploadAudio(
    File file, {
    String? duration,
  }) async {
    ensureProductId();

    try {
      state = state.copyWith(
        clearError: true,
      );

      final repository =
          ref.read(storageRepositoryProvider);

      final storagePath =
          await repository.uploadAudio(
        file: file,
        productId: state.productId!,
      );

      state = state.copyWith(
        audioStoragePath: storagePath,
        audioDuration: duration,
      );

      return storagePath;
    } catch (error) {
      setError(error.toString());
      return null;
    }
  }

  void setAudioDuration(String duration) {
    state = state.copyWith(
      audioDuration: duration,
    );
  }

  void clearAudio() {
    state = state.copyWith(
      audioStoragePath: '',
      audioDuration: '',
    );
  }

  // ═══════════════════════════════════════════════
  // STORY
  // ═══════════════════════════════════════════════

  void setLanguage(String language) {
    state = state.copyWith(
      selectedLanguage: language,
    );
  }

  void setArtisanStory(String value) {
    state = state.copyWith(
      artisanStory: value,
    );
  }

  // ═══════════════════════════════════════════════
  // PRODUCT DETAILS
  // ═══════════════════════════════════════════════

  void setName(String value) {
    state = state.copyWith(
      name: value,
    );
  }

  void setDescription(String value) {
    state = state.copyWith(
      description: value,
    );
  }

  void setCategory(String value) {
    state = state.copyWith(
      category: value,
    );
  }

  void setCraftTechnique(String value) {
    state = state.copyWith(
      craftTechnique: value,
    );
  }

  void setMaterial(String value) {
    state = state.copyWith(
      material: value,
    );
  }

  void setOrigin(String value) {
    state = state.copyWith(
      origin: value,
    );
  }

  void setHsnCode(String value) {
    state = state.copyWith(
      hsnCode: value,
    );
  }

  void setPrice(double? value) {
    state = state.copyWith(
      price: value,
    );
  }

  void setStockQuantity(int value) {
    if (value < 0) {
      value = 0;
    }

    state = state.copyWith(
      stockQuantity: value,
    );
  }

  void increaseStock() {
    state = state.copyWith(
      stockQuantity:
          state.stockQuantity + 1,
    );
  }

  void decreaseStock() {
    if (state.stockQuantity <= 0) {
      return;
    }

    state = state.copyWith(
      stockQuantity:
          state.stockQuantity - 1,
    );
  }

  // ═══════════════════════════════════════════════
  // GI TAG
  // ═══════════════════════════════════════════════

  void setGiTagVerified(bool value) {
    state = state.copyWith(
      giTagVerified: value,
    );
  }

  void setGiCertificateNumber(
    String value,
  ) {
    state = state.copyWith(
      giCertificateNumber: value,
    );
  }

  // ═══════════════════════════════════════════════
  // AI STATE
  // ═══════════════════════════════════════════════

  void setAutoFilling(bool value) {
    state = state.copyWith(
      isAutoFilling: value,
    );
  }

  void setGeneratingDescription(
    bool value,
  ) {
    state = state.copyWith(
      isGeneratingDescription: value,
    );
  }

  void setSuggestingPrice(bool value) {
    state = state.copyWith(
      isSuggestingPrice: value,
    );
  }

  void setDetectingCategory(bool value) {
    state = state.copyWith(
      isDetectingCategory: value,
    );
  }

  void setExtractingTechnique(
    bool value,
  ) {
    state = state.copyWith(
      isExtractingTechnique: value,
    );
  }

  void setSuggestedPrice(
    String? price,
  ) {
    state = state.copyWith(
      suggestedPrice: price,
      clearSuggestedPrice:
          price == null,
    );
  }

  void setSuggestedPriceRange(
    String? range,
  ) {
    state = state.copyWith(
      suggestedPriceRange: range,
      clearSuggestedPriceRange:
          range == null,
    );
  }

  // ═══════════════════════════════════════════════
  // PUBLISH
  // ═══════════════════════════════════════════════

  Future<bool> publishProduct() async {
    if (state.isPublishing) {
      return false;
    }

    if (state.productId == null) {
      setError(
        'Product ID is missing.',
      );
      return false;
    }

    if (state.name.trim().isEmpty) {
      setError(
        'Product name is required.',
      );
      return false;
    }

    if (state.price == null ||
        state.price! <= 0) {
      setError(
        'Enter a valid product price.',
      );
      return false;
    }

    if (state.stockQuantity < 0) {
      setError(
        'Stock quantity cannot be negative.',
      );
      return false;
    }

    if (state.images.isEmpty) {
      setError(
        'Add at least one product image.',
      );
      return false;
    }

    final missingUploads =
        state.images.any(
      (image) =>
          image.storagePath == null ||
          image.storagePath!.isEmpty,
    );

    if (missingUploads) {
      setError(
        'Please wait for all product images to upload.',
      );
      return false;
    }

    state = state.copyWith(
      isPublishing: true,
      clearError: true,
    );

    try {
      final product = Product(
        id: state.productId,
        name: state.name.trim(),
        description:
            state.description.trim(),
        artisanStory:
            state.artisanStory.trim(),
        origin: state.origin.trim(),
        material:
            state.material.trim(),
        craftTechnique:
            state.craftTechnique.trim(),
        category:
            state.category.trim(),
        language:
            state.selectedLanguage,
        price: state.price!,
        stockQuantity:
            state.stockQuantity,
        hsnCode:
            state.hsnCode.trim(),
        giTagVerified:
            state.giTagVerified,
        giCertificateNumber:
            state.giCertificateNumber.trim(),
        imageUrls:
            state.images
                .map(
                  (image) =>
                      image.storagePath!,
                )
                .toList(),
        status: 'published',
      );

      final repository =
          ref.read(
        productRepositoryProvider,
      );

      await repository.createProduct(
        product,
      );

      state = state.copyWith(
        isPublishing: false,
        clearError: true,
      );

      return true;
    } catch (error) {
      state = state.copyWith(
        isPublishing: false,
        errorMessage:
            error.toString(),
      );

      return false;
    }
  }

  // ═══════════════════════════════════════════════
  // UI STATE
  // ═══════════════════════════════════════════════

  void setListening(bool value) {
    state = state.copyWith(
      isListening: value,
    );
  }

  void setPublishing(bool value) {
    state = state.copyWith(
      isPublishing: value,
    );
  }

  // ═══════════════════════════════════════════════
  // ERRORS
  // ═══════════════════════════════════════════════

  void setError(String? message) {
    state = state.copyWith(
      errorMessage: message,
      clearError: message == null,
    );
  }

  // ═══════════════════════════════════════════════
  // RESET
  // ═══════════════════════════════════════════════

  void reset() {
    state = const AddProductState();
  }
}

final addProductProvider =
    NotifierProvider<
        AddProductNotifier,
        AddProductState>(
  AddProductNotifier.new,
);