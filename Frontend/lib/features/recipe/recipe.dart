import 'package:flutter/material.dart';
import '../../core/model_common.dart';
import '../../core/utils/app_colors.dart';
import '../meal/meal_plan.dart';

class RecipeSubmitData {
  final int? recipeId;
  final String name;
  final String description;
  final int? cookingTimeMinutes;
  final int? servings;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  RecipeSubmitData({
    this.recipeId,
    required this.name,
    required this.description,
    this.cookingTimeMinutes,
    this.servings,
    required this.ingredients,
    required this.steps,
  });
}

class RecipeIngredient {
  const RecipeIngredient({
    required this.foodId,
    this.foodName,
    this.unit,
    required this.quantity,
    this.isMainIngredient = false,
  });
  final int foodId;
  final String? foodName;
  final String? unit;
  final double quantity;
  final bool isMainIngredient;

  factory RecipeIngredient.fromJson(Json j) => RecipeIngredient(
    foodId: toInt(j['foodId']),
    foodName: j['foodName']?.toString(),
    unit: j['unit']?.toString(),
    quantity: toDouble(j['quantity']),
    isMainIngredient: j['isMainIngredient'] == true,
  );
}

class RecipeStep {
  const RecipeStep({
    required this.stepNumber,
    required this.title,
    required this.description,
  });
  final int stepNumber;
  final String title;
  final String description;

  factory RecipeStep.fromJson(Json j) => RecipeStep(
    stepNumber: toInt(j['stepNumber']),
    title: j['title']?.toString() ?? '',
    description: j['description']?.toString() ?? '',
  );
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    this.cookingTimeMinutes,
    this.servings,
    required this.createdById,
    required this.createdByName,
    required this.createdAt,
    required this.updatedAt,
    required this.ingredients,
    required this.steps,
  });

  final int id;
  final String name;
  final String description;
  final int? cookingTimeMinutes;
  final int? servings;
  final int createdById;
  final String createdByName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;

  factory Recipe.fromJson(Json j) {
    return Recipe(
      id: toInt(j['id']),
      name: j['name']?.toString() ?? '',
      description: j['description']?.toString() ?? '',
      cookingTimeMinutes: j['cookingTimeMinutes'] == null ? null : toInt(j['cookingTimeMinutes']),
      servings: j['servings'] == null ? null : toInt(j['servings']),
      createdById: toInt(j['createdById']),
      createdByName: j['createdByName']?.toString() ?? '',
      createdAt: toDate(j['createdAt']) ?? DateTime.now(),
      updatedAt: toDate(j['updatedAt']) ?? DateTime.now(),
      ingredients: asList(
        j['ingredients'],
      ).map(RecipeIngredient.fromJson).toList(),
      steps: asList(j['steps']).map(RecipeStep.fromJson).toList(),
    );
  }
}

class RecipeSuggestion {
  const RecipeSuggestion({
    required this.recipe,
    required this.total,
    required this.available,
    required this.canCook,
    required this.expiring,
    required this.ingredients,
  });
  final Recipe recipe;
  final int total;
  final int available;
  final bool canCook;
  final List<String> expiring;
  final List<MealIngredient> ingredients;

  List<MealIngredient> get missing =>
      ingredients.where((ingredient) => !ingredient.enough).toList();

  factory RecipeSuggestion.fromJson(Json j) => RecipeSuggestion(
    recipe: Recipe.fromJson(asJson(j['recipe'])),
    total: toInt(j['totalIngredients']),
    available: toInt(j['availableIngredients']),
    canCook: j['canCook'] == true,
    expiring: ((j['expiringIngredients'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    ingredients: asList(j['ingredients']).map(MealIngredient.fromJson).toList(),
  );
}
