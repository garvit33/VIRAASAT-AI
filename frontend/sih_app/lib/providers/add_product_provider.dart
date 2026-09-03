import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/core/utils/product_id_generator.dart';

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
  final List<ProductImage> images;

  final bool isListening;
  final bool isGeneratingDescription;
  final bool isSuggestingPrice;
  final bool isDetectingCategory;
  final bool isExtractingTechnique;
  final bool isPublishing;

  final String selectedLanguage;
  final String artisanStory;
  final String category;
  final String craftTechnique;

  final String? productId;

  final bool giTagVerified;

  final String? suggestedPrice;
  final String? errorMessage;

  const AddProductState({
    this.productId,
    this.images = const [],
    this.isListening = false,
    this.isGeneratingDescription = false,
    this.isSuggestingPrice = false,
    this.isDetectingCategory = false,
    this.isExtractingTechnique = false,
    this.isPublishing = false,
    this.selectedLanguage = 'Hindi',
    this.artisanStory = '',
    this.category = '',
    this.craftTechnique = '',
    this.giTagVerified = false,
    this.suggestedPrice,
    this.errorMessage,
  });

  AddProductState copyWith({
    List<ProductImage>? images,
    String? productId,
    bool? isListening,
    bool? isGeneratingDescription,
    bool? isSuggestingPrice,
    bool? isDetectingCategory,
    bool? isExtractingTechnique,
    bool? isPublishing,
    String? selectedLanguage,
    String? artisanStory,
    String? category,
    String? craftTechnique,
    bool? giTagVerified,
    String? suggestedPrice,
    String? errorMessage,
    bool clearError = false,
    bool clearSuggestedPrice = false,
  }) {
    return AddProductState(
      productId: productId ?? this.productId,

      images: images ?? this.images,

      isListening:
          isListening ?? this.isListening,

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

      isPublishing:
          isPublishing ?? this.isPublishing,

      selectedLanguage:
          selectedLanguage ?? this.selectedLanguage,

      artisanStory:
          artisanStory ?? this.artisanStory,

      category:
          category ?? this.category,

      craftTechnique:
          craftTechnique ?? this.craftTechnique,

      giTagVerified:
          giTagVerified ?? this.giTagVerified,

      suggestedPrice:
          clearSuggestedPrice
              ? null
              : suggestedPrice ?? this.suggestedPrice,

      errorMessage:
          clearError
              ? null
              : errorMessage ?? this.errorMessage,
    );
  }
}

final addProductProvider =
    NotifierProvider<
        AddProductNotifier,
        AddProductState>(
  AddProductNotifier.new,
);

class AddProductNotifier
    extends Notifier<AddProductState> {

  @override
  AddProductState build() {
    return const AddProductState();
  }

  // --------------------------------------------------
  // PRODUCT ID
  // --------------------------------------------------

  void ensureProductId() {
    if (state.productId != null) return;

    state = state.copyWith(
      productId: ProductIdGenerator.generate(),
    );
  }

  // --------------------------------------------------
  // IMAGE
  // --------------------------------------------------

  void addImage(File image) {
    ensureProductId();

    state = state.copyWith(
      images: [
        ...state.images,
        ProductImage(
          original: image,
        ),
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

      images[index] =
          image.copyWith(
        storagePath: storagePath,
      );

      state = state.copyWith(
        images: images,
      );
    } catch (error) {
      state = state.copyWith(
        errorMessage: error.toString(),
      );
    }
  }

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

  // --------------------------------------------------
  // AUDIO
  // --------------------------------------------------

  Future<String?> uploadAudio(File file) async {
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

      return storagePath;
    } catch (error) {
      state = state.copyWith(
        errorMessage: error.toString(),
      );

      return null;
    }
  }

  // --------------------------------------------------
  // LANGUAGE
  // --------------------------------------------------

  void setLanguage(String language) {
    state = state.copyWith(
      selectedLanguage: language,
    );
  }

  // --------------------------------------------------
  // ARTISAN STORY
  // --------------------------------------------------

  void setArtisanStory(String value) {
    state = state.copyWith(
      artisanStory: value,
    );
  }

  // --------------------------------------------------
  // CATEGORY
  // --------------------------------------------------

  void setCategory(String value) {
    state = state.copyWith(
      category: value,
    );
  }

  // --------------------------------------------------
  // CRAFT TECHNIQUE
  // --------------------------------------------------

  void setCraftTechnique(String value) {
    state = state.copyWith(
      craftTechnique: value,
    );
  }

  // --------------------------------------------------
  // GI TAG
  // --------------------------------------------------

  void setGiTagVerified(bool value) {
    state = state.copyWith(
      giTagVerified: value,
    );
  }

  // --------------------------------------------------
  // VOICE
  // --------------------------------------------------

  void setListening(bool value) {
    state = state.copyWith(
      isListening: value,
    );
  }

  // --------------------------------------------------
  // AI DESCRIPTION
  // --------------------------------------------------

  void setGeneratingDescription(
    bool value,
  ) {
    state = state.copyWith(
      isGeneratingDescription: value,
    );
  }

  // --------------------------------------------------
  // AI CATEGORY
  // --------------------------------------------------

  void setDetectingCategory(
    bool value,
  ) {
    state = state.copyWith(
      isDetectingCategory: value,
    );
  }

  // --------------------------------------------------
  // AI TECHNIQUE
  // --------------------------------------------------

  void setExtractingTechnique(
    bool value,
  ) {
    state = state.copyWith(
      isExtractingTechnique: value,
    );
  }

  // --------------------------------------------------
  // AI PRICE
  // --------------------------------------------------

  void setSuggestingPrice(bool value) {
    state = state.copyWith(
      isSuggestingPrice: value,
    );
  }

  void setSuggestedPrice(String? price) {
    state = state.copyWith(
      suggestedPrice: price,
      clearSuggestedPrice:
          price == null,
    );
  }

  // --------------------------------------------------
  // PUBLISH
  // --------------------------------------------------

  void setPublishing(bool value) {
    state = state.copyWith(
      isPublishing: value,
    );
  }

  // --------------------------------------------------
  // ERROR
  // --------------------------------------------------

  void setError(String? message) {
    state = state.copyWith(
      errorMessage: message,
      clearError: message == null,
    );
  }
}