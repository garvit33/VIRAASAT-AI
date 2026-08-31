import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class AIGenerateButton extends StatelessWidget {
  final bool isGenerating;
  final VoidCallback? onPressed;

  const AIGenerateButton({
    super.key,
    required this.isGenerating,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: isGenerating ? null : onPressed,

      icon: const Icon(
        Icons.auto_awesome,
        size: 18,
      ),

      label: Text(
        isGenerating ? 'Creating...' : 'AI Generate',
      ),

      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
      ),
    );
  }
}