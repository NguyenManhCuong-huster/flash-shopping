import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

class BaseModalBottomSheet extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String subtitle;
  final Widget child;
  final double? maxHeightFactor;
  final bool isScrollable;
  const BaseModalBottomSheet({
    super.key,
    required this.title,
    this.icon,
    required this.subtitle,
    required this.child,
    this.maxHeightFactor = 0.8,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: screenHeight * maxHeightFactor!,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppThemeColors.background.resolve(context),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppThemeColors.slateBorder.resolve(context),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),

                        if (icon != null)
                          Row(
                            children: [
                              Icon(icon, size: 16, color: AppThemeColors.primary.resolve(context)),
                              const SizedBox(width: 8),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  color: AppThemeColors.muted.resolve(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        LucideIcons.x,
                        size: 24,
                        color: AppThemeColors.muted.resolve(context),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Divider(
                  height: 25,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                Flexible(
                  child: isScrollable
                      ? SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: child,
                        )
                      : child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showBaseModalBottomSheet<T>({
  required BuildContext context,
  required String title,
  IconData? icon,
  required String subtitle,
  required Widget child,
  double maxHeightFactor = 0.8,
  bool isScrollable = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.8),
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return BaseModalBottomSheet(
        title: title,
        subtitle: subtitle,
        icon: icon,
        maxHeightFactor: maxHeightFactor,
        isScrollable: isScrollable,
        child: child,
      );
    },
  );
}
