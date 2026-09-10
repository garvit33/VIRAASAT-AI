import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/generated_listing.dart';
import '../models/product.dart';
import '../repositories/ai_catalog_repository.dart';
import '../providers/product_provider.dart';
import '../providers/storage_provider.dart';
import 'package:sih_app/core/utils/product_id_generator.dart';
/// The image selected by the artisan.
///
/// For the MVP we intentionally keep only one image.
/// The original local file is sent directly to the AI API.
/// It is uploaded to Supabase Storage only when the product
/// is finally saved.
class ProductImage {
  final File original;
  final String? storagePath;

  const ProductImage({
    required this.original,
    this.storagePath,
  });

  ProductImage copyWith({
    File? original,
    String? storagePath,
    bool clearStoragePath = false,
  }) {
    return ProductImage(
      original: original ?? this.original,
      storagePath: clearStoragePath
          ? null
          : storagePath ?? this.storagePath,
    );
  }
}

class AddProductState {
  final String? productId;

  final ProductImage? image;

  /// Voice remains local.
  /// It is sent directly to the AI backend and is never
  /// uploaded to Supabase Storage for this MVP.
  final File? audioFile;
  final String? audioDuration;

  /// Language used for the AI request.
  final String selectedLanguage;

  /// Optional seller hint / description before AI generation.
  final String artisanStory;

  // AI generated / editable product fields.
  final String name;
  final String description;
  final String category;
  final String craftTechnique;
  final String material;
  final List<String> secondaryMaterials;
  final String origin;
  final double? price;
  final int stockQuantity;
  final List<String> tags;

  // AI metadata.
  final String? localDescription;
  final String? transcript;
  final String? translatedInput;
  final String? aiProvider;
  final double? aiConfidence;
  final List<String> aiWarnings;
  final String? suggestedPriceRange;

  final bool isAutoFilling;
  final bool isPublishing;

  final String? errorMessage;

  const AddProductState({
    this.productId,
    this.image,
    this.audioFile,
    this.audioDuration,
    this.selectedLanguage = 'Hindi',
    this.artisanStory = '',
    this.name = '',
    this.description = '',
    this.category = '',
    this.craftTechnique = '',
    this.material = '',
    this.secondaryMaterials = const [],
    this.origin = '',
    this.price,
    this.stockQuantity = 1,
    this.tags = const [],
    this.localDescription,
    this.transcript,
    this.translatedInput,
    this.aiProvider,
    this.aiConfidence,
    this.aiWarnings = const [],
    this.suggestedPriceRange,
    this.isAutoFilling = false,
    this.isPublishing = false,
    this.errorMessage,
  });

  AddProductState copyWith({
    String? productId,
    ProductImage? image,
    File? audioFile,
    String? audioDuration,
    String? selectedLanguage,
    String? artisanStory,
    String? name,
    String? description,
    String? category,
    String? craftTechnique,
    String? material,
    List<String>? secondaryMaterials,
    String? origin,
    double? price,
    int? stockQuantity,
    List<String>? tags,
    String? localDescription,
    String? transcript,
    String? translatedInput,
    String? aiProvider,
    double? aiConfidence,
    List<String>? aiWarnings,
    String? suggestedPriceRange,
    bool? isAutoFilling,
    bool? isPublishing,
    String? errorMessage,
    bool clearImage = false,
    bool clearAudioFile = false,
    bool clearAudioDuration = false,
    bool clearLocalDescription = false,
    bool clearTranscript = false,
    bool clearTranslatedInput = false,
    bool clearAiProvider = false,
    bool clearAiConfidence = false,
    bool clearSuggestedPriceRange = false,
    bool clearError = false,
  }) {
    return AddProductState(
      productId: productId ?? this.productId,

      image: clearImage ? null : image ?? this.image,

      audioFile: clearAudioFile
          ? null
          : audioFile ?? this.audioFile,

      audioDuration: clearAudioDuration
          ? null
          : audioDuration ?? this.audioDuration,

      selectedLanguage:
          selectedLanguage ?? this.selectedLanguage,

      artisanStory:
          artisanStory ?? this.artisanStory,

      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      craftTechnique:
          craftTechnique ?? this.craftTechnique,
      material: material ?? this.material,

      secondaryMaterials:
          secondaryMaterials ?? this.secondaryMaterials,

      origin: origin ?? this.origin,
      price: price ?? this.price,
      stockQuantity:
          stockQuantity ?? this.stockQuantity,

      tags: tags ?? this.tags,

      localDescription: clearLocalDescription
          ? null
          : localDescription ?? this.localDescription,

      transcript: clearTranscript
          ? null
          : transcript ?? this.transcript,

      translatedInput: clearTranslatedInput
          ? null
          : translatedInput ?? this.translatedInput,

      aiProvider: clearAiProvider
          ? null
          : aiProvider ?? this.aiProvider,

      aiConfidence: clearAiConfidence
          ? null
          : aiConfidence ?? this.aiConfidence,

      aiWarnings:
          aiWarnings ?? this.aiWarnings,

      suggestedPriceRange:
          clearSuggestedPriceRange
              ? null
              : suggestedPriceRange ??
                  this.suggestedPriceRange,

      isAutoFilling:
          isAutoFilling ?? this.isAutoFilling,

      isPublishing:
          isPublishing ?? this.isPublishing,

      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

class AddProductNotifier
    extends Notifier<AddProductState> {
  @override
  AddProductState build() {
    return const AddProductState();
  }

  // =========================================================
  // EXISTING PRODUCT
  // =========================================================

  void loadExistingProduct(Product product) {
    state = AddProductState(
      productId: product.id,
      selectedLanguage:
          product.localDescription != null
              ? product.localDescription!.isNotEmpty
                  ? 'Hindi'
                  : 'Hindi'
              : 'Hindi',

      name: product.craftTitle,
      description: product.craftStory,
      category: product.category,
      craftTechnique:
          product.craftTechnique,
      material: product.primaryMaterial,
      secondaryMaterials:
          product.secondaryMaterials,
      origin:
          product.artisanLocation ?? '',
      price: product.priceInr,
      stockQuantity:
          product.availableStock,
      tags: product.tags,
      localDescription:
          product.localDescription,
      transcript:
          product.transcript,
      translatedInput:
          product.translatedInput,
      aiProvider:
          product.aiProvider,
      aiConfidence:
          product.aiConfidence,
      aiWarnings:
          product.aiWarnings,
    );
  }

  // =========================================================
  // PRODUCT ID
  // =========================================================

  void ensureProductId() {
    if (state.productId != null &&
        state.productId!.isNotEmpty) {
      return;
    }

    // The database generates UUIDs.
    // We don't need to manufacture a product ID just
    // to select/upload the image anymore.
    //
    // The final product creation flow will create the
    // product first and then upload the image using the
    // returned product ID.
  }

  // =========================================================
  // IMAGE
  // =========================================================

  void addImage(File image) {
    state = state.copyWith(
      image: ProductImage(original: image),
      clearError: true,
    );
  }

  void replaceImage(File image) {
    state = state.copyWith(
      image: ProductImage(original: image),
      clearError: true,
    );
  }

  void removeImage() {
    state = state.copyWith(
      clearImage: true,
      clearError: true,
    );
  }

  /// Upload the final seller-selected image.
  ///
  /// IMPORTANT:
  /// This is NOT called when selecting an image.
  /// It is called only during the final save/publish flow.
  Future<String?> uploadFinalImage({
    required String productId,
  }) async {
    final selectedImage = state.image;

    if (selectedImage == null) {
      setError('Add a product image first.');
      return null;
    }

    if (!await selectedImage.original.exists()) {
      setError(
        'The selected product image is no longer available.',
      );
      return null;
    }

    try {
      final storageRepository =
          ref.read(storageRepositoryProvider);

      final storagePath =
          await storageRepository.uploadProductImage(
        file: selectedImage.original,
        productId: productId,
      );

      state = state.copyWith(
        image: selectedImage.copyWith(
          storagePath: storagePath,
        ),
        clearError: true,
      );

      return storagePath;
    } catch (error) {
      setError(
        'Image upload failed: ${error.toString()}',
      );
      return null;
    }
  }

  // =========================================================
  // AUDIO
  // =========================================================

  /// Stores the voice recording locally.
  ///
  /// No Supabase upload happens here.
  Future<void> setAudioFile(
    File file, {
    String? duration,
  }) async {
    if (!await file.exists()) {
      setError(
        'The recorded audio is no longer available.',
      );
      return;
    }

    final size = await file.length();

    if (size == 0) {
      setError(
        'The recorded voice note is empty.',
      );
      return;
    }

    state = state.copyWith(
      audioFile: file,
      audioDuration: duration,
      clearError: true,
    );
  }

  void setAudioDuration(String duration) {
    state = state.copyWith(
      audioDuration: duration,
    );
  }

  void clearAudio() {
    state = state.copyWith(
      clearAudioFile: true,
      clearAudioDuration: true,
      clearError: true,
    );
  }

  // =========================================================
  // AI INPUT
  // =========================================================

  void setLanguage(String language) {
    state = state.copyWith(
      selectedLanguage: language,
    );
  }

  /// Optional hint provided by the artisan.
  void setArtisanStory(String value) {
    state = state.copyWith(
      artisanStory: value,
    );
  }

  // =========================================================
  // PRODUCT FIELDS
  // =========================================================

  void setName(String value) {
    state = state.copyWith(name: value);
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

  void setSecondaryMaterials(
    List<String> value,
  ) {
    state = state.copyWith(
      secondaryMaterials: value,
    );
  }

  void setOrigin(String value) {
    state = state.copyWith(
      origin: value,
    );
  }

  void setPrice(double? value) {
    state = state.copyWith(
      price: value,
    );
  }

  void setStockQuantity(int value) {
    state = state.copyWith(
      stockQuantity: value < 0 ? 0 : value,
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

  void setTags(List<String> value) {
    state = state.copyWith(tags: value);
  }

  // =========================================================
  // AI GENERATION
  // =========================================================

  Future<void> generateCatalogListing({
    required String artisanName,
  }) async {
    if (state.isAutoFilling) {
      return;
    }

    final image = state.image?.original;

    if (image == null) {
      setError(
        'Add a product photo before using AI.',
      );
      return;
    }

    if (artisanName.trim().isEmpty) {
      setError(
        'Add your artisan name to your profile before using AI.',
      );
      return;
    }

    if (!await image.exists()) {
      setError(
        'The selected product image is no longer available.',
      );
      return;
    }

    File? audio = state.audioFile;

    if (audio != null) {
      if (!await audio.exists()) {
        audio = null;

        state = state.copyWith(
          clearAudioFile: true,
          clearAudioDuration: true,
        );
      } else if (await audio.length() == 0) {
        audio = null;

        state = state.copyWith(
          clearAudioFile: true,
          clearAudioDuration: true,
        );
      }
    }

    state = state.copyWith(
      isAutoFilling: true,
      clearError: true,
    );

    try {
      final listing = await ref
          .read(aiCatalogRepositoryProvider)
          .generateListing(
            artisanName: artisanName.trim(),
            description:
                state.artisanStory.trim(),
            languageCode:
                _languageCode(
              state.selectedLanguage,
            ),
            image: image,
            audio: audio,
          );

      _applyGeneratedListing(listing);
    } catch (error) {
      setError(error.toString());
    } finally {
      state = state.copyWith(
        isAutoFilling: false,
      );
    }
  }

  String _languageCode(String language) {
    const codes = {
      'Hindi': 'hi',
      'English': 'en',
      'Bengali': 'bn',
      'Gujarati': 'gu',
      'Marathi': 'mr',
      'Tamil': 'ta',
      'Telugu': 'te',
      'Rajasthani': 'raj',
    };

    return codes[language] ??
        language.toLowerCase();
  }

  void _applyGeneratedListing(
    GeneratedListing listing,
  ) {
    state = state.copyWith(
      name:
          listing.craftTitle ?? state.name,

      description:
          listing.craftStory ??
              state.description,

      localDescription:
          listing.localDescription,

      material:
          listing.primaryMaterial ??
              state.material,

      secondaryMaterials:
          listing.secondaryMaterials,

      craftTechnique:
          listing.craftTechnique ??
              state.craftTechnique,

      category:
          listing.category ??
              state.category,

      price:
          listing.priceInr ?? state.price,

      stockQuantity:
          listing.availableStock ??
              state.stockQuantity,

      origin:
          listing.artisanLocation ??
              state.origin,

      tags: listing.tags,

      transcript:
          listing.transcript,

      translatedInput:
          listing.translatedInput,

      aiProvider:
          listing.aiProvider,

      aiConfidence:
          listing.confidence,

      aiWarnings:
          listing.warnings,

      suggestedPriceRange:
          _priceRange(listing),

      clearError: true,
    );
  }

  String? _priceRange(
    GeneratedListing listing,
  ) {
    if (listing.marketPriceMin == null &&
        listing.marketPriceMax == null) {
      return null;
    }

    final min =
        listing.marketPriceMin
                ?.toStringAsFixed(0) ??
            '?';

    final max =
        listing.marketPriceMax
                ?.toStringAsFixed(0) ??
            '?';

    return '₹$min - ₹$max';
  }

  // =========================================================
  // FINAL PRODUCT
  // =========================================================

  Future<bool> saveProduct({
    required String artisanId,
    required String artisanName,
  }) async {
    if (state.isPublishing) {
      return false;
    }

    final image = state.image;

    if (image == null) {
      setError(
        'Add a product image.',
      );
      return false;
    }

    if (state.name.trim().isEmpty) {
      setError(
        'Product title is required.',
      );
      return false;
    }

    if (state.description.trim().isEmpty) {
      setError(
        'Product description is required.',
      );
      return false;
    }

    if (state.category.trim().isEmpty) {
      setError(
        'Product category is required.',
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

    if (!await image.original.exists()) {
      setError(
        'The selected product image is no longer available.',
      );
      return false;
    }

    state = state.copyWith(
      isPublishing: true,
      clearError: true,
    );

    try {
      /*
       * The product needs an ID before the image can be stored.
       *
       * We generate the ID locally only for this save transaction.
       * This ID is a UUID-compatible value and is sent to Supabase.
       */
      final productId =
          _generateUuid();

      final storagePath =
          await uploadFinalImage(
        productId: productId,
      );

      if (storagePath == null ||
          storagePath.isEmpty) {
        state = state.copyWith(
          isPublishing: false,
        );
        return false;
      }

      final product = Product(
        id: productId,
        artisanId: artisanId,

        craftTitle:
            state.name.trim(),

        craftStory:
            state.description.trim(),

        localDescription:
            state.localDescription,

        primaryMaterial:
            state.material.trim(),

        secondaryMaterials:
            state.secondaryMaterials,

        craftTechnique:
            state.craftTechnique.trim(),

        category:
            state.category.trim(),

        priceInr:
            state.price!,

        availableStock:
            state.stockQuantity,

        artisanLocation:
            state.origin.trim().isEmpty
                ? null
                : state.origin.trim(),

        tags: state.tags,

        transcript:
            state.transcript,

        translatedInput:
            state.translatedInput,

        aiProvider:
            state.aiProvider,

        aiConfidence:
            state.aiConfidence,

        aiWarnings:
            state.aiWarnings,

        imageUrl:
            storagePath,

        status: 'draft',
      );

      await ref
          .read(productRepositoryProvider)
          .createProduct(product);

      state = state.copyWith(
        productId: productId,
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

  // =========================================================
  // UI STATE
  // =========================================================

  void setListening(bool value) {
    // Kept for compatibility with existing voice UI.
    // Actual recording is controlled by the voice widget.
  }

  void setPublishing(bool value) {
    state = state.copyWith(
      isPublishing: value,
    );
  }

  // =========================================================
  // ERRORS
  // =========================================================

  void setError(String? message) {
    state = state.copyWith(
      errorMessage: message,
      clearError: message == null,
    );
  }

  // =========================================================
  // RESET
  // =========================================================

  void reset() {
    state = const AddProductState();
  }

  // =========================================================
  // UUID
  // =========================================================

  String _generateUuid() {
  return ProductIdGenerator.generate();
}
}

final addProductProvider =
    NotifierProvider<
        AddProductNotifier,
        AddProductState>(
  AddProductNotifier.new,
);

final aiCatalogRepositoryProvider =
    Provider<AiCatalogRepository>((ref) {
  return AiCatalogRepository();
});