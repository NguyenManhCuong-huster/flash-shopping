import '../../core/model_common.dart';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_theme_colors.dart';

enum CategoryType {
  meat(1, 'Thịt', LucideIcons.beef, AppThemeColors.redBadge, AppThemeColors.redBadgeLabel),
  seafood(2, 'Cá & hải sản', LucideIcons.fish, AppThemeColors.blueBadge, AppThemeColors.blueBadge),
  vegetable(3, 'Rau củ', LucideIcons.leaf, AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  fruit(4, 'Trái cây', LucideIcons.apple, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  dairy(5, 'Trứng', LucideIcons.egg, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  canned(6, 'Đồ hộp', LucideIcons.can, AppThemeColors.slateBadge, AppThemeColors.slateBadge),
  dryFood(7, 'Đồ khô', LucideIcons.wheat, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  spice(8, 'Gia vị', LucideIcons.droplet, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  drink(9, 'Đồ uống', LucideIcons.cupSoda, AppThemeColors.blueBadge, AppThemeColors.blueBadge),
  unknown(10, 'Khác', LucideIcons.helpCircle, AppThemeColors.slateBadge, AppThemeColors.slateBadge),
  milk(11, 'Sữa', LucideIcons.milk, AppThemeColors.blueBadge, AppThemeColors.blueBadgeLabel);

  final int id;
  final String label;
  final IconData icon;
  final AppThemeColor badgeColor;
  final AppThemeColor color;

  const CategoryType(this.id, this.label, this.icon, this.badgeColor, this.color);

  static CategoryType getCategoryTypeFromId(int id) {
    return CategoryType.values.firstWhere(
      (type) => type.id == id,
      orElse: () => CategoryType.unknown,
    );
  }
}
class NamedItem {
  const NamedItem({required this.id, required this.name, this.type});
  final int id;
  final String name;
  final String? type;

  factory NamedItem.fromJson(Json j) => NamedItem(
    id: toInt(j['id']),
    name: j['name']?.toString() ?? '',
    type: j['type']?.toString(),
  );

  @override
  bool operator ==(Object other) => other is NamedItem && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class FoodSubmitData {
  Food? existingFood;
  final String name;
  final NamedItem category;
  final NamedItem unit;
  FoodSubmitData({
    this.existingFood,
    required this.name,
    required this.category,
    required this.unit,
  });
}

class Food {
  const Food({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.category,
    required this.unit,
  });
  final int id;
  final String name;
  final String? imageUrl;
  final NamedItem category;
  final NamedItem unit;

  factory Food.fromJson(Json j) => Food(
    id: toInt(j['id']),
    name: j['name']?.toString() ?? '',
    imageUrl: j['imageUrl']?.toString(),
    category: NamedItem.fromJson(asJson(j['category'])),
    unit: NamedItem.fromJson(asJson(j['unit'])),
  );
}