import '../../core/model_common.dart';
import 'package:flutter/material.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../recipe/recipe.dart';

/// Dữ liệu form lên lịch bữa ăn: chọn công thức có sẵn ([recipeId]) hoặc công thức mới
/// vừa soạn trong form ([newRecipe], sẽ được tạo trước khi lập kế hoạch).
class MealPlanSubmitData {
  final int? recipeId;
  final RecipeSubmitData? newRecipe;
  final DateTime date;
  final MealPeriod mealPeriod;

  MealPlanSubmitData({
    this.recipeId,
    this.newRecipe,
    required this.date,
    required this.mealPeriod,
  });
}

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
  breakfast('breakfast', 'Bữa sáng', AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  lunch('lunch', 'Bữa trưa', AppThemeColors.emeraldBadge, AppThemeColors.emeraldBadgeLabel),
  dinner('dinner', 'Bữa tối', AppThemeColors.blueBadge, AppThemeColors.blueBadgeLabel);

  const MealPeriod(this.code, this.label, this.badgeColor, this.labelColor);
  final String code;
  final String label;
  final AppThemeColor badgeColor;
  final AppThemeColor labelColor;

  static MealPeriod of(String? code) => MealPeriod.values.firstWhere(
    (m) => m.code == code,
    orElse: () => MealPeriod.dinner,
  );
}

class MealPlan {
  const MealPlan({
    required this.id,
    required this.name,
    required this.plannedAt,
    required this.mealPeriod,
    this.recipeId,
    required this.ingredients,
    required this.cookingTimeMinutes,
    required this.servings,
  });
  final int id;
  final String name;
  final DateTime plannedAt;
  final MealPeriod mealPeriod;
  final int? recipeId;
  final List<MealIngredient> ingredients;
  final int cookingTimeMinutes;
  final int servings;

  factory MealPlan.fromJson(Json j) {
    final r = j['recipe'] is Map ? asJson(j['recipe']) : null;
    return MealPlan(
      id: toInt(j['id']),
<<<<<<< HEAD
      name: r?['name']?.toString() ?? 'Chưa chọn công thức',
      plannedAt: toDate(j['plannedAt']) ?? DateTime.now(),
      mealPeriod: MealPeriod.of(j['mealPeriod']?.toString()),
      recipeId: r == null ? null : toInt(r['id']),
      ingredients: asList(
        j['ingredients'],
      ).map(MealIngredient.fromJson).toList(),
      cookingTimeMinutes: r == null ? 0 : toInt(r['cookingTimeMinutes']),
      servings: r == null ? 1 : toInt(r['servings']),
=======
      name: r?['name']?.toString() ?? 'Công thức đã bị xóa',
      // 'date' là ngày địa phương YYYY-MM-DD: parse không đổi múi giờ
      date: DateTime.tryParse(j['date']?.toString() ?? '') ?? DateTime.now(),
      plannedAt: toDate(j['plannedAt']) ?? DateTime.now(),
      mealPeriod: MealPeriod.of((j['mealName'] ?? j['mealPeriod'])?.toString()),
      recipeId: r == null ? 0 : toInt(r['id']),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    );
  }
}

class MealIngredient {
  const MealIngredient({
    required this.foodId,
    this.foodName = '',
    this.unit = '',
<<<<<<< HEAD
    this.requiredQuantity,
=======
    required this.requiredQuantity,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    required this.availableQuantity,
    required this.missingQuantity,
    required this.enough,
    this.expiringSoon = false,
  });
  final int foodId;
  final String foodName;
  final String unit;

<<<<<<< HEAD
  /// null: công thức chỉ cần "có" nguyên liệu, không định lượng.
  final double? requiredQuantity;
=======
  /// null: nguyên liệu không định lượng ("cần có")
  final double requiredQuantity;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
  final double availableQuantity;
  final double missingQuantity;
  final bool enough;
  final bool expiringSoon;

<<<<<<< HEAD
  factory MealIngredient.fromJson(Json j) {
    final food = asJson(j['food']);
    return MealIngredient(
      foodId: toInt(j['foodId'] ?? food['id']),
      foodName: food['name']?.toString() ?? '',
      unit: food['unit']?.toString() ?? '',
      requiredQuantity: toDoubleOrNull(j['requiredQuantity']),
      availableQuantity: toDouble(j['availableQuantity']),
      missingQuantity: toDouble(j['missingQuantity']),
      enough: j['enough'] == true,
      expiringSoon: j['expiringSoon'] == true,
    );
  }
=======
  /// Backend: {food: {id, name, unit}, requiredQuantity, availableQuantity, missingQuantity, enough, expiringSoon}
  factory MealIngredient.fromJson(Json j) => MealIngredient(
    mealId: toInt(j['mealId']),
    foodId: toInt(j['foodId'] ?? asJson(j['food'])['id']),
    foodName: (j['foodName'] ?? asJson(j['food'])['name'])?.toString() ?? '',
    unit: (j['unit'] ?? asJson(j['food'])['unit'])?.toString() ?? '',
    requiredQuantity: toDouble(j['requiredQuantity']),
    availableQuantity: toDouble(j['availableQuantity']),
    missingQuantity: toDouble(j['missingQuantity']),
    enough: j['enough'] == true,
    expiringSoon: j['expiringSoon'] == true,
  );
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
}
