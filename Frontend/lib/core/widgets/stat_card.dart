import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../utils/app_theme_colors.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String title;
  final Color color;
  final VoidCallback? onTap;
  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.title,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onTap != null) ...[
            Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Xem chi tiết',
                    style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(LucideIcons.arrowRight, size: 16, color: color),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
