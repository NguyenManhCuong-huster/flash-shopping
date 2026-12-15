import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme_colors.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.saving,
    required this.onPressed,
    this.borderRadius,
    this.label = 'Lưu',
    this.icon,
    this.buttonColor,
  });

  final bool saving;
  final VoidCallback? onPressed;
  final double? borderRadius;
  final String label;
  final IconData? icon;
  final Color? buttonColor;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: saving ? null : onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: saving ? buttonColor?.withValues(alpha: 0.6) ?? AppThemeColors.primary.resolve(context).withValues(alpha: 0.6) : buttonColor ?? AppThemeColors.primary.resolve(context),
        borderRadius: BorderRadius.circular(borderRadius ?? 16),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              saving ? 'Đang xử lý...' : label,
              style: const TextStyle(
                color: AppColor.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            if (!saving && icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 16, color: AppColor.white),
            ],
          ],
        ),
      ),
    ),
  );
}