import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class VoiceInputWidget extends StatelessWidget {
  final bool isListening;
  final String language;
  final List<String> languages;
  final VoidCallback onMicPressed;
  final ValueChanged<String> onLanguageChanged;

  const VoiceInputWidget({
    super.key,
    required this.isListening,
    required this.language,
    required this.languages,
    required this.onMicPressed,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  return DropdownMenuItem(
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

          const SizedBox(height: 15),

          GestureDetector(
            onTap: onMicPressed,

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),

              height: 72,
              width: 72,

              decoration: BoxDecoration(
                color: isListening
                    ? AppColors.error
                    : AppColors.primary,

                shape: BoxShape.circle,
              ),

              child: Icon(
                isListening
                    ? Icons.graphic_eq
                    : Icons.mic_none,

                color: Colors.white,
                size: 32,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            isListening
                ? 'Listening...'
                : 'Tap to speak',

            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Speak naturally in your regional language',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}