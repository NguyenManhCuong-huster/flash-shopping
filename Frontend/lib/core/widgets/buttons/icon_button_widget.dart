import 'package:flutter/material.dart';
import '../../utils/app_theme_colors.dart';

class IconButtonWidget extends StatefulWidget {
  final IconData icon;
  final Color? buttonColor;
  final Color? iconColor;
  final VoidCallback? onTap;
  final bool showDot;
  const IconButtonWidget({
    super.key,
    this.buttonColor,
    this.iconColor,
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  @override
  State<IconButtonWidget> createState() => _IconButtonWidgetState();
}

class _IconButtonWidgetState extends State<IconButtonWidget> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color:
              widget.buttonColor ?? AppThemeColors.surface.resolve(context),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppThemeColors.slateBorder.resolve(context),
          ),
          boxShadow: [
            BoxShadow(
              color: AppThemeColors.shadow.resolve(context),
              blurRadius: 2,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              widget.icon,
              size: 24,
              color:
                  widget.iconColor ?? AppThemeColors.primary.resolve(context),
            ),
            if (widget.showDot)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppThemeColors.danger.resolve(context),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
