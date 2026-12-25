import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/model_common.dart';
import '../../core/utils/app_theme_colors.dart';

enum NotificationType {
  group(
    'group',
    'group_detail',
    LucideIcons.users,
    AppThemeColors.purpleBadge,
    AppThemeColors.purpleBorder,
    AppThemeColors.purpleBadgeLabel,
  ),
  shoppingSessionComplete(
    'shopping_session_complete',
    'shopping_session',
    LucideIcons.shoppingCart,
    AppThemeColors.blueBadge,
    AppThemeColors.blueBorder,
    AppThemeColors.blueBadgeLabel,
  ),
  shoppingSessionCreated(
    'shopping_session_assigned',
    'shopping_session',
    LucideIcons.shoppingCart,
    AppThemeColors.blueBadge,
    AppThemeColors.blueBorder,
    AppThemeColors.blueBadgeLabel,
  ),
  foodExpiring(
    'food_expiring',
    'fridge_item',
    LucideIcons.groceries,
    AppThemeColors.amberBadge,
    AppThemeColors.amberBorder,
    AppThemeColors.amberBadgeLabel,
  ),
  foodExpired(
    'food_expired',
    'fridge_item',
    LucideIcons.groceries,
    AppThemeColors.redBadge,
    AppThemeColors.redBorder,
    AppThemeColors.redBadgeLabel,
  ),
  recipe(
    'recipe',
    'recipe_detail',
    LucideIcons.chefHat,
    AppThemeColors.emeraldBadge,
    AppThemeColors.emeraldBorder,
    AppThemeColors.emeraldBadgeLabel,
  ),
  mealPlan(
    'mealPlan',
    'meal_plan',
    LucideIcons.calendarCheck,
    AppThemeColors.blueBadge,
    AppThemeColors.blueBorder,
    AppThemeColors.blueBadgeLabel,
  ),
  other('other', null, LucideIcons.bell, AppThemeColors.slateBadge, AppThemeColors.slateBorder, AppThemeColors.slateBadgeLabel);

  final String type;
  final String? routeName;
  final IconData icon;
  final AppThemeColor badgeColor;
  final AppThemeColor borderColor;
  final AppThemeColor color;

  const NotificationType(
    this.type,
    this.routeName,
    this.icon,
    this.badgeColor,
    this.borderColor,
    this.color,
  );
  static NotificationType getTypeFromString(String type) {
    return NotificationType.values.firstWhere(
      (t) => t.type == type,
      orElse: () => NotificationType.other,
    );
  }
}

/// Thông báo trong ứng dụng (nhắc hạn sử dụng - UC06).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.isRead,
    required this.createdAt,
  });
  final int id;
  final NotificationType type;
  final String title;
  final String body;
  final Json data;
  final bool isRead;
  final DateTime createdAt;

  int? get fridgeItemId =>
      data['fridgeItemId'] == null ? null : toInt(data['fridgeItemId']);

  int? get shoppingSessionId => data['shoppingSessionId'] == null
      ? null
      : toInt(data['shoppingSessionId']);

  int? get recipeId =>
      data['recipeId'] == null ? null : toInt(data['recipeId']);

  int? get mealPlanId =>
      data['mealPlanId'] == null ? null : toInt(data['mealPlanId']);

  factory AppNotification.fromJson(Json j) => AppNotification(
    id: toInt(j['id']),
    type: NotificationType.getTypeFromString(j['type']?.toString() ?? ''),
    title: j['title']?.toString() ?? '',
    body: j['body']?.toString() ?? '',
    data: asJson(j['data']),
    isRead: j['read'] == true,
    createdAt: toDate(j['createdAt']) ?? DateTime.now(),
  );
}

class FoodStat {
  const FoodStat(
    this.foodName,
    this.unit,
    this.category,
    this.purchased,
    this.added,
    this.consumed,
    this.discarded,
  );
  final String foodName;
  final String unit;
  final String category;
  final double purchased;
  final double added;
  final double consumed;
  final double discarded;

  factory FoodStat.fromJson(Json j) => FoodStat(
    j['foodName']?.toString() ?? '',
    j['unit']?.toString() ?? '',
    j['category']?.toString() ?? '',
    toDouble(j['purchased']),
    toDouble(j['added']),
    toDouble(j['consumed']),
    toDouble(j['discarded']),
  );
}

class CategoryStat {
  const CategoryStat(
    this.category,
    this.inEvents,
    this.consumeEvents,
    this.discardEvents,
  );
  final String category;
  final int inEvents;
  final int consumeEvents;
  final int discardEvents;

  factory CategoryStat.fromJson(Json j) => CategoryStat(
    j['category']?.toString() ?? '',
    toInt(j['inEvents']),
    toInt(j['consumeEvents']),
    toInt(j['discardEvents']),
  );
}

/// Báo cáo mua sắm & tiêu thụ (UC10).
class StatsReport {
  const StatsReport({
    required this.from,
    required this.to,
    required this.totals,
    required this.wasteRate,
    required this.lists,
    required this.items,
    required this.purchasedItems,
    required this.byFood,
    required this.byCategory,
  });

  final String from;
  final String to;
  final Map<String, int> totals;
  final double wasteRate;
  final int lists;
  final int items;
  final int purchasedItems;
  final List<FoodStat> byFood;
  final List<CategoryStat> byCategory;

  factory StatsReport.fromJson(Json j) {
    final shopping = asJson(j['shopping']);
    return StatsReport(
      from: j['from']?.toString() ?? '',
      to: j['to']?.toString() ?? '',
      totals: asJson(j['totals']).map((k, v) => MapEntry(k, toInt(v))),
      wasteRate: toDouble(j['wasteRate']),
      lists: toInt(shopping['lists']),
      items: toInt(shopping['items']),
      purchasedItems: toInt(shopping['purchasedItems']),
      byFood: asList(j['byFood']).map(FoodStat.fromJson).toList(),
      byCategory: asList(j['byCategory']).map(CategoryStat.fromJson).toList(),
    );
  }
}

enum StockEventType {
  purchase(value: 'purchase', label: 'Đã mua'),
  add(value: 'add', label: 'Nhập tay'),
  consume(value: 'consume', label: 'Đã dùng'),
  discard(value: 'discard', label: 'Bỏ đi'),
  adjust(value: 'adjust', label: 'Điều chỉnh'),
  remove(value: 'remove', label: 'Xóa khỏi tủ'),
  other(value: 'other', label: 'Khác');

  final String value;
  final String label;

  const StockEventType({required this.value, required this.label});

  static StockEventType fromValue(String value) {
    return StockEventType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => StockEventType.other,
    );
  }
}

class StockEvent {
  const StockEvent({
    required this.id,
    required this.type,
    required this.foodName,
    required this.unit,
    required this.quantity,
    this.actorName,
    this.note,
    required this.occurredAt,
  });
  final int id;
  final StockEventType type;
  final String foodName;
  final String unit;
  final double quantity;
  final String? actorName;
  final String? note;
  final DateTime occurredAt;

  factory StockEvent.fromJson(Json j) => StockEvent(
    id: toInt(j['id']),
    type: StockEventType.fromValue(j['type']?.toString() ?? ''),
    foodName: j['foodName']?.toString() ?? '',
    unit: j['unit']?.toString() ?? '',
    quantity: toDouble(j['quantity']),
    actorName: asJson(j['actor'])['name']?.toString(),
    note: j['note']?.toString(),
    occurredAt: toDate(j['occurredAt']) ?? DateTime.now(),
  );
}

/// Nhật ký hệ thống (trang quản trị).
class AuditLog {
  const AuditLog({
    required this.id,
    required this.action,
    this.entityType,
    this.entityId,
    required this.source,
    this.actorName,
    this.actorEmail,
    required this.occurredAt,
    required this.metadata,
  });
  final int id;
  final String action;
  final String? entityType;
  final int? entityId;
  final String source;
  final String? actorName;
  final String? actorEmail;
  final DateTime occurredAt;
  final Json metadata;

  factory AuditLog.fromJson(Json j) {
    final actor = asJson(j['actor']);
    return AuditLog(
      id: toInt(j['id']),
      action: j['action']?.toString() ?? '',
      entityType: j['entityType']?.toString(),
      entityId: j['entityId'] == null ? null : toInt(j['entityId']),
      source: j['source']?.toString() ?? 'app',
      actorName: actor['name']?.toString(),
      actorEmail: actor['email']?.toString(),
      occurredAt: toDate(j['occurredAt']) ?? DateTime.now(),
      metadata: asJson(j['metadata']),
    );
  }
}
