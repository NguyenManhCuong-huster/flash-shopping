import 'meal_plan.dart';
import '../shopping/shopping.dart';
import 'meal_plan_repository.dart';
import '../../core/utils/validators.dart';

class MealPlanService {
  MealPlanService(this._mealPlanRepo);
  final MealPlanRepository _mealPlanRepo;

  Future<List<MealPlan>> week(DateTime start) => _mealPlanRepo.listMealPlans(
    from: isoDate(start),
    to: isoDate(start.add(const Duration(days: 6))),
  );
  Future<MealPlan> mealPlan(int id) => _mealPlanRepo.getMealPlan(id);
  Future<MealPlan> createMealPlan({
    required int recipeId,
    required DateTime plannedAt,
    required MealPeriod period,
  }) => _mealPlanRepo.createMealPlan(
    recipeId: recipeId,
    plannedAt: plannedAt,
    period: period.code,
  );

  Future<void> deleteMealPlan(int mealPlanId) =>
      _mealPlanRepo.deleteMealPlan(mealPlanId);

  Future<List<MealIngredient>> ingredientsForMealPlan(MealPlan mealPlan) =>
      _mealPlanRepo.ingredients(mealPlanId: mealPlan.id);
  Future<List<MealIngredient>> ingredientsForDay(DateTime day) =>
      _mealPlanRepo.ingredients(date: isoDate(day));

  /// Thao tác tùy chọn riêng (extend): không tự chạy khi lưu kế hoạch.
  Future<ShoppingSession?> addMissingToShopping({
    int? mealPlanId,
    DateTime? day,
    int? sessionId,
    String? newShoppingSessionName,
    String? assignToMember,
  }) => _mealPlanRepo.addMissingToShopping(
    mealPlanId: mealPlanId,
    day: day,
    sessionId: sessionId,
    newShoppingSessionName: newShoppingSessionName,
    assignToMember: assignToMember,
  );
}
