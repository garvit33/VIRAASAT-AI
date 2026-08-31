import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddProductState {
  final List<File> images;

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

  final bool giTagVerified;

  final String? suggestedPrice;
  final String? errorMessage;

  const AddProductState({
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
    List<File>? images,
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
      images: images ?? this.images,
      isListening: isListening ?? this.isListening,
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

  // IMAGE

  void addImage(File image) {
    state = state.copyWith(
      images: [
        ...state.images,
        image,
      ],
    );
  }

  void removeImage(int index) {
    final images =
        List<File>.from(state.images);

    if (index < 0 || index >= images.length) {
      return;
    }

    images.removeAt(index);

    state = state.copyWith(
      images: images,
    );
  }

  // LANGUAGE

  void setLanguage(String language) {
    state = state.copyWith(
      selectedLanguage: language,
    );
  }

  // ARTISAN STORY

  void setArtisanStory(String value) {
    state = state.copyWith(
      artisanStory: value,
    );
  }

  // CATEGORY

  void setCategory(String value) {
    state = state.copyWith(
      category: value,
    );
  }

  // CRAFT TECHNIQUE

  void setCraftTechnique(String value) {
    state = state.copyWith(
      craftTechnique: value,
    );
  }

  // GI TAG

  void setGiTagVerified(bool value) {
    state = state.copyWith(
      giTagVerified: value,
    );
  }

  // VOICE

  void setListening(bool value) {
    state = state.copyWith(
      isListening: value,
    );
  }

  // AI DESCRIPTION

  void setGeneratingDescription(bool value) {
    state = state.copyWith(
      isGeneratingDescription: value,
    );
  }

  // AI CATEGORY

  void setDetectingCategory(bool value) {
    state = state.copyWith(
      isDetectingCategory: value,
    );
  }

  // AI TECHNIQUE

  void setExtractingTechnique(bool value) {
    state = state.copyWith(
      isExtractingTechnique: value,
    );
  }

  // AI PRICE

  void setSuggestingPrice(bool value) {
    state = state.copyWith(
      isSuggestingPrice: value,
    );
  }

  void setSuggestedPrice(String? price) {
    state = state.copyWith(
      suggestedPrice: price,
      clearSuggestedPrice: price == null,
    );
  }

  // PUBLISH

  void setPublishing(bool value) {
    state = state.copyWith(
      isPublishing: value,
    );
  }

  // ERROR

  void setError(String? message) {
    state = state.copyWith(
      errorMessage: message,
      clearError: message == null,
    );
  }
}