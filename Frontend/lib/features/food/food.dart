import '../../core/model_common.dart';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

enum CategoryType {
  meat(1, 'Thịt', LucideIcons.beef, AppThemeColors.redBadge, AppThemeColors.redBadgeLabel),
  seafood(2, 'Cá & hải sản', LucideIcons.fish, AppThemeColors.blueBadge, AppThemeColors.blueBadge),
  vegetable(3, 'Rau củ', LucideIcons.leaf, AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  fruit(4, 'Trái cây', LucideIcons.apple, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  dairy(5, 'Trứng & sữa', LucideIcons.egg, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  canned(6, 'Đồ hộp', LucideIcons.can, AppThemeColors.slateBadge, AppThemeColors.slateBadge),
  dryFood(7, 'Đồ khô', LucideIcons.wheat, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  spice(8, 'Gia vị', LucideIcons.droplet, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  drink(9, 'Đồ uống', LucideIcons.cupSoda, AppThemeColors.blueBadge, AppThemeColors.blueBadge),
  unknown(10, 'Khác', LucideIcons.helpCircle, AppThemeColors.slateBadge, AppThemeColors.slateBadge);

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

/// Dữ liệu form cất món đã mua vào tủ lạnh.
class AddPurchasedItemSubmitData {
  const AddPurchasedItemSubmitData({
    required this.useWithin,
    required this.location,
    this.note,
  });
  final DateTime useWithin;
  final StorageLocation location;
  final String? note;
}

/// Dữ liệu form sửa mục trong tủ lạnh (hạn dùng, vị trí, ghi chú).
class FridgeItemSubmitData {
  const FridgeItemSubmitData({this.useWithin, this.location, this.note});
  final DateTime? useWithin;
  final StorageLocation? location;
  final String? note;
}

/// Dữ liệu form dùng/bỏ một phần hoặc hết mục trong tủ lạnh.
class ConsumeFridgeItemSubmitData {
  const ConsumeFridgeItemSubmitData({
    required this.quantity,
    required this.discard,
    this.note,
  });
  final double quantity;
  final bool discard;
  final String? note;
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

enum StorageLocation {
  cool('cool', 'Ngăn mát', LucideIcons.airVent, AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  freezer('freezer', 'Ngăn đông', LucideIcons.snowflake, AppThemeColors.blueBadge, AppThemeColors.blueBadgeLabel),
  other('other', 'Khác', LucideIcons.archive, AppThemeColors.slateBadge, AppThemeColors.slateBadgeLabel);

  final String code;
  final String label;
  final IconData? icon;
  final AppThemeColor badgeColor;
  final AppThemeColor color;

  const StorageLocation(this.code, this.label, this.icon, this.badgeColor, this.color);

  static StorageLocation of(String? code) => StorageLocation.values.firstWhere(
    (l) => l.code == code,
    orElse: () => StorageLocation.cool,
  );
}

enum FridgeItemStatus {
  fresh('fresh', 'Tươi', AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  expiring('expiring', 'Sắp hết hạn', AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  expired('expired', 'Hết hạn', AppThemeColors.redBadge, AppThemeColors.redBadgeLabel);

  const FridgeItemStatus(this.code, this.label, this.badgeColor, this.color);
  final String code;
  final String label;
  final AppThemeColor badgeColor;
  final AppThemeColor color;
  static FridgeItemStatus of(String? code) => FridgeItemStatus.values
      .firstWhere((s) => s.code == code, orElse: () => FridgeItemStatus.fresh);
}

class FridgeItem {
  const FridgeItem({
    required this.id,
    required this.food,
    required this.quantity,
    required this.useWithin,
    required this.location,
    this.note,
    required this.version,
    required this.status,
    required this.daysLeft,
    this.purchasedAt,
    this.storedAt,
  });

  final int id;
  final Food food;
  final double quantity;
  final DateTime useWithin;
  final StorageLocation location;
  final String? note;
  final int version; // Phiên bản bản ghi để phát hiện cập nhật đồng thời (gửi kèm khi sửa/tiêu thụ).
  final FridgeItemStatus status;
  final int daysLeft;
  final DateTime? purchasedAt;
  final DateTime? storedAt;

  factory FridgeItem.fromJson(Json j) => FridgeItem(
    id: toInt(j['id']),
    food: Food.fromJson(asJson(j['food'])),
    quantity: toDouble(j['quantity']),
    useWithin: toDate(j['useWithin']) ?? DateTime.now(),
    location: StorageLocation.of(j['location']?.toString()),
    note: j['note']?.toString(),
    version: toInt(j['version']),
    status: FridgeItemStatus.of(j['status']?.toString()),
    daysLeft: toInt(j['daysLeft']),
    purchasedAt: toDate(j['purchasedAt']),
    storedAt: toDate(j['storedAt']) ?? toDate(j['createdAt']),
  );
}

class FridgeSummary {
  const FridgeSummary({this.total = 0, this.cool = 0, this.freezer = 0, this.fresh = 0, this.expiring = 0, this.expired = 0});
  final int total;
  final int cool;
  final int freezer;
  final int fresh;
  final int expiring;
  final int expired;

  factory FridgeSummary.fromJson(Json j) => FridgeSummary(
    total: toInt(j['total']),
    cool: toInt(j['cool']),
    freezer: toInt(j['freezer']),
    fresh: toInt(j['fresh']),
    expiring: toInt(j['expiring']),
    expired: toInt(j['expired']),
  );
}

class FridgeResult {
  const FridgeResult(
    this.items,
    this.summary, {
    this.page = 1,
    this.totalPages = 1,
  });
  final List<FridgeItem> items;
  final FridgeSummary summary;
  final int page;
  final int totalPages;
}
