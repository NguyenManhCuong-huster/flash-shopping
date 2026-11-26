import '../../core/model_common.dart';
import 'meal_plan.dart';
import '../recipe/recipe.dart';
import '../shopping/shopping.dart';
import 'meal_plan_repository.dart';
import '../../core/utils/validators.dart';

/// UC07 công thức, UC08 kế hoạch bữa ăn, UC09 gợi ý món.
class MealService {
  MealService(this._repo);
  final MealPlanRepository _repo;

  Future<List<MealPlan>> week(DateTime start) => _repo.mealPlans(
    from: isoDate(start),
    to: isoDate(start.add(const Duration(days: 6))),
  );
  Future<MealPlan> mealPlan(int id) => _repo.mealPlan(id);
  Future<MealPlan> createMealPlan({
    required Recipe recipe,
    required DateTime date,
    required MealPeriod period,
  }) => _repo.createMealPlan(
    recipeId: recipe.id,
    date: isoDate(date),
    period: period.code,
  );

  Future<void> deleteMealPlan(int mealPlanId) =>
      _repo.deleteMealPlan(mealPlanId);

  Future<List<MealIngredient>> ingredientsForMealPlan(MealPlan plan) =>
      _repo.ingredients(planId: plan.id);
  Future<List<MealIngredient>> ingredientsForDay(DateTime day) =>
      _repo.ingredients(date: isoDate(day));

  /// Thao tác tùy chọn riêng (extend): không tự chạy khi lưu kế hoạch.
  Future<ShoppingSession?> addMissingToShopping({
    required int mealPlanId,
    int? sessionId,
    String? newShoppingSessionName,
    String? assignToMember,
  }) => _repo.addMissingToShopping(
    mealPlanId: mealPlanId,
    sessionId: sessionId,
    newShoppingSessionName: newShoppingSessionName,
    assignToMember: assignToMember,
  );
}
