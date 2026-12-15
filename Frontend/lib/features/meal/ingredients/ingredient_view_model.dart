import '../meal_service.dart';
import '../meal_plan.dart';
import '../../food/food.dart';
import '../../food/food_service.dart';
import '../../shopping/shopping_service.dart';
import '../../shopping/shopping.dart';
import '../../../core/base_view_model.dart';

class IngredientsViewModel extends BaseViewModel {
  IngredientsViewModel(
    this._foodService,
    this._mealService,
    this._shopping, {
    this.mealPlan,
    this.day,
  });
  final FoodService _foodService;
  final MealPlanService _mealService;
  final ShoppingService _shopping;
  final MealPlan? mealPlan;
  final DateTime? day;

  Map<int, Food> foods = {};

  List<MealIngredient> items = [];
  List<MealIngredient> get missing =>
      items.where((i) => !i.enough).toList();

  Future<void> load() => runLoad(
    () async => items = mealPlan != null
        ? await _mealService.ingredientsForMealPlan(mealPlan!)
        : await _mealService.ingredientsForDay(day!),
  );

  Future<void> loadFoods(List<MealIngredient> ingredients) async {
    final foodIds = ingredients.map((e) => e.foodId).toSet();

    final results = await Future.wait(
      foodIds
          .where((id) => !foods.containsKey(id))
          .map((id) => _foodService.getFood(id)),
    );

    for (final food in results) {
      foods[food.id] = food;
    }
  }

  Future<List<ShoppingSession>> openLists() async =>
      (await _shopping.sessions()).items;

  // Future<ShoppingSession?> addMissingItemsToShoppingSession(List<Food> missingItems, {int? sessionId}) => runSave(
  //   () => _mealService.addMissingToShopping(
  //     mealPlan: mealPlan,
  //     day: day,
  //     sessionId: sessionId,
  //   ),
  // );
}
