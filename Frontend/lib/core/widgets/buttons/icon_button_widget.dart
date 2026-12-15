import 'dart:ui';
import 'package:flutter/material.dart';
import '../../utils/app_theme_colors.dart';

class IconButtonWidget extends StatefulWidget {
  final IconData icon;
  final Color? buttonColor;
  final Color? iconColor;
  final VoidCallback? onTap;
  const IconButtonWidget({
    super.key,
    this.buttonColor,
    this.iconColor,
    required this.icon,
    required this.onTap,
  });

  @override
  State<IconButtonWidget> createState() => _IconButtonWidgetState();
}

class _IconButtonWidgetState extends State<IconButtonWidget> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color:
              widget.buttonColor ?? AppThemeColors.iconButton.resolve(context),
          shape: BoxShape.circle,
          border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
          // boxShadow: [
          //   BoxShadow(
          //     color: AppThemeColors.shadow.resolve(context),
          //     blurRadius: 4,
          //     offset: Offset(0, 4),
          //   ),
          // ],
        ),
        child: Icon(
          widget.icon,
          size: 24,
          color: widget.iconColor ?? AppThemeColors.primary.resolve(context),
        ),
      ),
    );
  }
}
