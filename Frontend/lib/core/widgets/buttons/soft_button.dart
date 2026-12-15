import 'package:flutter/material.dart';
import '../../utils/app_theme_colors.dart';

class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.onPressed,

    this.label = 'Lưu',
    this.labelColor,
    this.borderRadius = 16,
  });

  final VoidCallback? onPressed;
  final double borderRadius;
  final String label;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: labelColor ?? AppThemeColors.primary.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
