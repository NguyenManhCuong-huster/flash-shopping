import '../../core/model_common.dart';
import 'package:flutter/material.dart';
import '../../core/utils/app_colors.dart';

/// Tham chiếu rút gọn tới thực phẩm (id, tên, đơn vị).
class FoodRef {
  const FoodRef(this.id, this.name, this.unit, {this.imageUrl});
  final int id;
  final String name;
  final String unit;
  final String? imageUrl;

  factory FoodRef.fromJson(Json j) => FoodRef(
    toInt(j['id']),
    j['name']?.toString() ?? '',
    j['unit']?.toString() ?? '',
    imageUrl: j['imageUrl']?.toString(),
  );
}

enum MealPeriod {
  breakfast('sáng', 'Bữa sáng', AppColor.amber50, AppColor.amber500),
  lunch('trưa', 'Bữa trưa', AppColor.green50, AppColor.green500),
  dinner('tối', 'Bữa tối', AppColor.blue50, AppColor.blue500);

  const MealPeriod(this.code, this.label, this.badgeColor, this.labelColor);
  final String code;
  final String label;
  final Color badgeColor;
  final Color labelColor;

  static MealPeriod of(String? code) => MealPeriod.values.firstWhere(
    (m) => m.code == code,
    orElse: () => MealPeriod.dinner,
  );
}

class MealPlan {
  const MealPlan({
    required this.id,
    required this.name,
    required this.date,
    required this.plannedAt,
    required this.mealPeriod,
    required this.recipeId,
  });
  final int id;
  final String name;
  final DateTime date;
  final DateTime plannedAt;
  final MealPeriod mealPeriod;
  final int recipeId;

  factory MealPlan.fromJson(Json j) {
    final r = j['recipe'] is Map ? asJson(j['recipe']) : null;
    return MealPlan(
      id: toInt(j['id']),
      name: r == null ? null : r['name'],
      date: toDate(j['date']) ?? DateTime.now(),
      plannedAt: toDate(j['plannedAt']) ?? DateTime.now(),
      mealPeriod: MealPeriod.of(j['mealPeriod']?.toString()),
      recipeId: r == null ? null : r['id'],
    );
  }
}

class MealIngredient {
  const MealIngredient({
    required this.mealId,
    required this.foodId,
    required this.requiredQuantity,
    required this.availableQuantity,
    required this.missingQuantity,
    required this.enough,
    this.expiringSoon = false,
  });
  final int mealId;
  final int foodId;
  final double requiredQuantity;
  final double availableQuantity;
  final double missingQuantity;
  final bool enough;
  final bool expiringSoon;

  factory MealIngredient.fromJson(Json j) => MealIngredient(
    mealId: toInt(j['mealId']),
    foodId: toInt(j['foodId']),
    requiredQuantity: toDouble(j['requiredQuantity']),
    availableQuantity: toDouble(j['availableQuantity']),
    missingQuantity: toDouble(j['missingQuantity']),
    enough: j['enough'] == true,
    expiringSoon: j['expiringSoon'] == true,
  );
}
