import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class VoiceInputWidget extends StatelessWidget {
  final bool isListening;
  final String language;
  final List<String> languages;
  final String inputText;

  final VoidCallback onMicPressed;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<String> onTextChanged;

  const VoiceInputWidget({
    super.key,
    required this.isListening,
    required this.language,
    required this.languages,
    required this.inputText,
    required this.onMicPressed,
    required this.onLanguageChanged,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LANGUAGE
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.language,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Language',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              DropdownButton<String>(
                value: language,
                underline: const SizedBox(),
                items: languages.map((item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    onLanguageChanged(value);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ARTISAN STORY INPUT
          TextField(
            maxLines: 5,
            onChanged: onTextChanged,
            decoration: InputDecoration(
              hintText: 'Tell us about your craft...',

              filled: true,
              fillColor: Colors.white,

              contentPadding:
                  const EdgeInsets.all(16),

              suffixIcon: Padding(
                padding: const EdgeInsets.all(8),
                child: GestureDetector(
                  onTap: onMicPressed,
                  child: CircleAvatar(
                    backgroundColor:
                        isListening
                            ? AppColors.error
                            : AppColors.primary,
                    child: Icon(
                      isListening
                          ? Icons.graphic_eq
                          : Icons.mic_none,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),

            controller: TextEditingController(
              text: inputText,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            isListening
                ? 'Listening... Speak naturally'
                : 'Type or speak in your regional language',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}