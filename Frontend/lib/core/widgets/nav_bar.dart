import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

class NavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const NavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppThemeColors.slateCard.resolve(context).withValues(alpha: 0.8),
        backgroundBlendMode: BlendMode.overlay,
        border: Border.all(
          color: AppThemeColors.slateBorder.resolve(context),
        ),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildNavItem(context, LucideIcons.house, 'Trang chủ', 0),
          ),
          Expanded(
            child: _buildNavItem(
              context,
              LucideIcons.shoppingBasket,
              'Mua sắm',
              1,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              context,
              LucideIcons.refrigerator,
              'Tủ lạnh',
              2,
            ),
          ),
          Expanded(
            child: _buildNavItem(context, LucideIcons.utensils, 'Thực đơn', 3),
          ),
          Expanded(
            child: _buildNavItem(context, LucideIcons.settings, 'Cài đặt', 4),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    int index,
  ) {
    bool isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.navigationBar
                    .resolve(context)
                    .withValues(alpha: 0.6)
              : AppColor.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected
                  ? AppThemeColors.primary.resolve(context)
                  : AppThemeColors.muted.resolve(context),
            ),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppThemeColors.primary.resolve(context)
                    : AppThemeColors.muted.resolve(context),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
