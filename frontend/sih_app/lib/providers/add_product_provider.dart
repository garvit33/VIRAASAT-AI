import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddProductState {
  final File? image;
  final bool isListening;
  final bool isGenerating;
  final bool isPublishing;
  final String selectedLanguage;
  final String? errorMessage;

  const AddProductState({
    this.image,
    this.isListening = false,
    this.isGenerating = false,
    this.isPublishing = false,
    this.selectedLanguage = 'Hindi',
    this.errorMessage,
  });

  AddProductState copyWith({
    File? image,
    bool clearImage = false,
    bool? isListening,
    bool? isGenerating,
    bool? isPublishing,
    String? selectedLanguage,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AddProductState(
      image: clearImage ? null : (image ?? this.image),
      isListening: isListening ?? this.isListening,
      isGenerating: isGenerating ?? this.isGenerating,
      isPublishing: isPublishing ?? this.isPublishing,
      selectedLanguage:
          selectedLanguage ?? this.selectedLanguage,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final addProductProvider =
    NotifierProvider<AddProductNotifier, AddProductState>(
  AddProductNotifier.new,
);

class AddProductNotifier
    extends Notifier<AddProductState> {

  @override
  AddProductState build() {
    return const AddProductState();
  }

  void setLanguage(String language) {
    state = state.copyWith(
      selectedLanguage: language,
    );
  }

  void setImage(File image) {
    state = state.copyWith(
      image: image,
    );
  }

  void removeImage() {
    state = state.copyWith(
      clearImage: true,
    );
  }

  void setListening(bool value) {
    state = state.copyWith(
      isListening: value,
    );
  }

  void setGenerating(bool value) {
    state = state.copyWith(
      isGenerating: value,
    );
  }

  void setPublishing(bool value) {
    state = state.copyWith(
      isPublishing: value,
    );
  }

  void setError(String? message) {
    state = state.copyWith(
      errorMessage: message,
      clearError: message == null,
    );
  }
}