import 'package:flutter/material.dart';
import '../../core/model_common.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_theme_colors.dart';
import '../food/food.dart';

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
  });
  final double quantity;
  final bool discard;
}


enum StorageLocation {
  cool('cool', 'Tủ mát', LucideIcons.airVent, AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  freezer('freezer', 'Tủ đông', LucideIcons.snowflake, AppThemeColors.blueBadge, AppThemeColors.blueBadgeLabel),
  other('other', 'Khác', LucideIcons.archive, AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  unknown('unknown', 'Không xác định', LucideIcons.archive, AppThemeColors.slateBadge, AppThemeColors.slateBadgeLabel);
  final String code;
  final String label;
  final IconData? icon;
  final AppThemeColor badgeColor;
  final AppThemeColor color;

  const StorageLocation(this.code, this.label, this.icon, this.badgeColor, this.color);

  static StorageLocation of(String? code) => StorageLocation.values.firstWhere(
    (l) => l.code == code,
    orElse: () => StorageLocation.unknown,
  );
}

enum FridgeItemStatus {
  fresh('fresh', 'Tươi', AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  expiring('expiring', 'Sắp hết hạn', AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  expired('expired', 'Hết hạn', AppThemeColors.redBadge, AppThemeColors.redBadgeLabel),
  unknown('unknown', 'Không xác định', AppThemeColors.slateBadge, AppThemeColors.slateBadgeLabel);

  const FridgeItemStatus(this.code, this.label, this.badgeColor, this.color);
  final String code;
  final String label;
  final AppThemeColor badgeColor;
  final AppThemeColor color;
  static FridgeItemStatus of(String? code) => FridgeItemStatus.values
      .firstWhere((s) => s.code == code, orElse: () => FridgeItemStatus.unknown);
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
    this.usageHistory = const [],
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
  final List<FridgeUsage> usageHistory;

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
    usageHistory: asList(j['usageHistory']).map(FridgeUsage.fromJson).toList(),
  );
}

class FridgeUsage {
  const FridgeUsage({
    required this.quantity,
    required this.remainingQuantity,
    required this.unitName,
    required this.occurredAt,
  });

  final double quantity;
  final double remainingQuantity;
  final String unitName;
  final DateTime occurredAt;

  factory FridgeUsage.fromJson(Json j) => FridgeUsage(
    quantity: (j['quantity'] as num).toDouble(),
    remainingQuantity: (j['remainingQuantity'] as num).toDouble(),
    unitName: j['unitName'] as String,
    occurredAt: DateTime.parse(j['occurredAt'] as String).toLocal(),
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
