import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/product_id_generator.dart';
import '../models/generated_listing.dart';
import '../models/product.dart';
import '../repositories/ai_catalog_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/storage_provider.dart';


/// Single product image selected locally.
///
/// The image stays on the device during AI generation.
/// It is uploaded to Supabase Storage only when the
/// seller finally saves the product.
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

  // Voice stays local for MVP.
  final File? audioFile;
  final String? audioDuration;

  // AI language.
  final String selectedLanguage;

  // Optional seller hint before AI generation.
  final String artisanStory;

  // Editable/generated product fields.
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

      image: clearImage
          ? null
          : image ?? this.image,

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

      material:
          material ?? this.material,

      secondaryMaterials:
          secondaryMaterials ?? this.secondaryMaterials,

      origin:
          origin ?? this.origin,

      price:
          price ?? this.price,

      stockQuantity:
          stockQuantity ?? this.stockQuantity,

      tags:
          tags ?? this.tags,

      localDescription:
          clearLocalDescription
              ? null
              : localDescription ?? this.localDescription,

      transcript:
          clearTranscript
              ? null
              : transcript ?? this.transcript,

      translatedInput:
          clearTranslatedInput
              ? null
              : translatedInput ?? this.translatedInput,

      aiProvider:
          clearAiProvider
              ? null
              : aiProvider ?? this.aiProvider,

      aiConfidence:
          clearAiConfidence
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

      errorMessage:
          clearError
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

  // ============================================================
  // EXISTING PRODUCT
  // ============================================================

  void loadExistingProduct(Product product) {
    state = AddProductState(
      productId: product.id,

      selectedLanguage:
          _languageName(product.sourceLanguageCode),

      name: product.title.isNotEmpty
          ? product.title
          : product.craftTitle ?? '',

      description: product.description.isNotEmpty
          ? product.description
          : product.craftStory ?? '',

      category: product.category,

      craftTechnique:
          product.craftTechnique ?? '',

      material:
          product.primaryMaterial ??
              (product.materials.isNotEmpty
                  ? product.materials.first
                  : ''),

      secondaryMaterials:
          product.secondaryMaterials,

      origin:
          product.artisanLocation ?? '',

      price:
          product.priceInr.toDouble(),

      stockQuantity:
          product.availableStock,

      tags:
          product.tags,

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

  String _languageName(String code) {
    const names = {
      'hi': 'Hindi',
      'en': 'English',
      'bn': 'Bengali',
      'gu': 'Gujarati',
      'mr': 'Marathi',
      'ta': 'Tamil',
      'te': 'Telugu',
      'kn': 'Kannada',
      'pa': 'Punjabi',
      'raj': 'Rajasthani',
    };

    return names[code] ?? 'Hindi';
  }

  // ============================================================
  // PRODUCT ID
  // ============================================================

  void ensureProductId() {
    if (state.productId != null &&
        state.productId!.isNotEmpty) {
      return;
    }

    state = state.copyWith(
      productId: ProductIdGenerator.generate(),
    );
  }

  // ============================================================
  // IMAGE
  // ============================================================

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

  // ============================================================
  // AUDIO
  // ============================================================

  void setAudioFile(File? file) {
    if (file == null) {
      state = state.copyWith(
        clearAudioFile: true,
        clearAudioDuration: true,
      );
      return;
    }

    state = state.copyWith(
      audioFile: file,
      clearError: true,
    );
  }

  void setAudioDuration(String? duration) {
    state = state.copyWith(
      audioDuration: duration,
    );
  }

  void removeAudio() {
    state = state.copyWith(
      clearAudioFile: true,
      clearAudioDuration: true,
    );
  }

  // ============================================================
  // FORM FIELDS
  // ============================================================

  void setSelectedLanguage(String value) {
    state = state.copyWith(
      selectedLanguage: value,
    );
  }

  void setLanguage(String value) {
    setSelectedLanguage(value);
  }

  void setArtisanStory(String value) {
    state = state.copyWith(
      artisanStory: value,
    );
  }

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
    state = state.copyWith(
      tags: value,
    );
  }

  // ============================================================
  // AI GENERATION
  // ============================================================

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
      if (!await audio.exists() ||
          await audio.length() == 0) {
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
      'Kannada': 'kn',
      'Punjabi': 'pa',
      'Rajasthani': 'raj',
    };

    return codes[language] ?? 'unknown';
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
          listing.priceInr?.toDouble() ??
              state.price,

      stockQuantity:
          listing.availableStock ??
              state.stockQuantity,

      origin:
          listing.artisanLocation ??
              state.origin,

      tags:
          listing.tags,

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
        listing.marketPriceMin?.toString() ?? '?';

    final max =
        listing.marketPriceMax?.toString() ?? '?';

    return '₹$min - ₹$max';
  }

  // ============================================================
  // SAVE PRODUCT
  // ============================================================

  Future<bool> saveProduct({
    required String artisanId,
    required String artisanName,
  }) async {
    if (state.isPublishing) {
      return false;
    }

    final image = state.image;

    if (image == null) {
      setError('Add a product image.');
      return false;
    }

    if (artisanId.trim().isEmpty) {
      setError('Artisan profile is not available.');
      return false;
    }

    if (artisanName.trim().isEmpty) {
      setError('Artisan name is required.');
      return false;
    }

    if (state.name.trim().isEmpty) {
      setError('Product title is required.');
      return false;
    }

    if (state.description.trim().length < 10) {
      setError(
        'Product description must be at least 10 characters.',
      );
      return false;
    }

    if (state.category.trim().isEmpty) {
      setError('Product category is required.');
      return false;
    }

    if (state.material.trim().isEmpty) {
      setError('Primary material is required.');
      return false;
    }

    if (state.price == null ||
        state.price! <= 0) {
      setError('Enter a valid product price.');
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
      // --------------------------------------------------------
      // Resolve the account -> artisan relationship.
      // The app auth uses accounts.id, while products.artisan_id
      // must reference artisans.id.
      //
      // If the artisan row has not been created yet, sync a
      // minimal artisan profile through the existing backend
      // profile endpoint, then resolve the real artisan id.
      // --------------------------------------------------------

      var artisanResponse = await Supabase.instance.client
          .from('artisans')
          .select('id')
          .eq(
            'account_id',
            artisanId.trim(),
          )
          .maybeSingle();

      if (artisanResponse == null) {
        final currentUser = ref.read(authProvider).user;

        final craft = currentUser?.craft.trim().isNotEmpty == true
            ? currentUser!.craft.trim()
            : state.category.trim();

        final origin = currentUser?.origin.trim().isNotEmpty == true
            ? currentUser!.origin.trim()
            : (state.origin.trim().isNotEmpty ? state.origin.trim() : 'India');

        if (craft.isEmpty) {
          throw Exception(
            'Please add your craft category before publishing.',
          );
        }

        try {
          await ref.read(authProvider.notifier).updateProfile(
                name: artisanName.trim(),
                craft: craft,
                origin: origin,
                bio: currentUser?.bio.trim() ?? '',
                language: currentUser?.language ?? state.selectedLanguage,
              );
        } catch (error) {
          throw Exception(
            'Artisan profile update failed: $error',
          );
        }

        artisanResponse = await Supabase.instance.client
            .from('artisans')
            .select('id')
            .eq(
              'account_id',
              artisanId.trim(),
            )
            .maybeSingle();
      }

      if (artisanResponse == null) {
        throw Exception(
          'Profile API completed, but no artisan record was found for account ${artisanId.trim()}.',
        );
      }

      final realArtisanId =
          artisanResponse['id'] as String;

      // --------------------------------------------------------
      // Continue with product creation.
      // --------------------------------------------------------

            // We need the ID before uploading the image because
      // the storage path contains the product ID.
      ensureProductId();

      final productId = state.productId!;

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

      final materials = <String>[
        state.material.trim(),
        ...state.secondaryMaterials
            .map((e) => e.trim())
            .where(
              (e) => e.isNotEmpty,
            ),
      ];

      final product = Product(
        id: productId,

        // IMPORTANT:
        // Use artisans.id, NOT accounts.id.
        artisanId: realArtisanId,

        artisanName:
            artisanName.trim(),

        title:
            state.name.trim(),

        description:
            state.description.trim(),

        category:
            state.category.trim(),

        materials:
            materials,

        priceInr:
            state.price!.round(),

        imageUrl:
            storagePath,

        audioUrl:
            null,

        status:
            'draft',

        localDescription:
            state.localDescription ?? '',

        sourceLanguageCode:
            _languageCode(
          state.selectedLanguage,
        ),

        craftTitle:
            state.name.trim(),

        craftStory:
            state.description.trim(),

        primaryMaterial:
            state.material.trim(),

        secondaryMaterials:
            state.secondaryMaterials,

        craftTechnique:
            state.craftTechnique.trim(),

        hsnTaxCode:
            null,

        marketPriceMin:
            _parsePriceRangeMin(),

        marketPriceMax:
            _parsePriceRangeMax(),

        availableStock:
            state.stockQuantity,

        artisanLocation:
            state.origin.trim().isEmpty
                ? null
                : state.origin.trim(),

        tags:
            state.tags,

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
        errorMessage: error.toString(),
      );

      return false;
    }
  }

  int? _parsePriceRangeMin() {
    final value =
        state.suggestedPriceRange;

    if (value == null) {
      return null;
    }

    final match = RegExp(
      r'(\d+)',
    ).firstMatch(value);

    return match == null
        ? null
        : int.tryParse(
            match.group(1)!,
          );
  }

  int? _parsePriceRangeMax() {
    final value =
        state.suggestedPriceRange;

    if (value == null) {
      return null;
    }

    final matches = RegExp(
      r'(\d+)',
    ).allMatches(value).toList();

    if (matches.length < 2) {
      return null;
    }

    return int.tryParse(
      matches[1].group(1)!,
    );
  }

  // ============================================================
  // UI COMPATIBILITY
  // ============================================================

  void setListening(bool value) {
    // Kept for compatibility with the existing voice widget.
  }

  void setPublishing(bool value) {
    state = state.copyWith(
      isPublishing: value,
    );
  }

  // ============================================================
  // ERRORS
  // ============================================================

  void setError(String? message) {
    state = state.copyWith(
      errorMessage: message,
      clearError: message == null,
    );
  }

  // ============================================================
  // RESET
  // ============================================================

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