import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme_colors.dart';
class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.onPressed,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.label,
    this.labelColor,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final String? label;
  final Color? labelColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColor.emerald50,
        border: Border.all(color: borderColor ?? AppThemeColors.emeraldBorder.resolve(context)),
        borderRadius: BorderRadius.circular(borderRadius ?? 16),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label ?? 'Lưu',
              style: TextStyle(
                color: labelColor ?? AppThemeColors.primary.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 16),
              Icon(icon, size: 16, color: labelColor ?? AppThemeColors.primary.resolve(context)),
            ],
          ],
        ),
      ),
    ),
  );
}
