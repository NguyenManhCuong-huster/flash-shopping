import 'meal_service.dart';
import 'meal_plan.dart';
import '../group/account_service.dart';
import '../user/user.dart';
import '../shopping/shopping.dart';
import '../shopping/shopping_service.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_service.dart';
import '../../core/utils/format.dart';
import '../../core/base_view_model.dart';

class MealPlanViewModel extends BaseViewModel {
  MealPlanViewModel(this._mealService);
  final MealService _mealService;

  DateTime weekStart = _monday(DateTime.now());
  DateTime selectedDate = FormatUtils.dateOnly(DateTime.now());
  List<MealPlan> plans = [];

  static DateTime _monday(DateTime d) =>
      FormatUtils.dateOnly(d).subtract(Duration(days: d.weekday - 1));

  List<DateTime> get days =>
      List.generate(7, (i) => weekStart.add(Duration(days: i)));
  List<MealPlan> plansOf(DateTime day) => plans
      .where((p) => FormatUtils.dateOnly(p.date) == FormatUtils.dateOnly(day))
      .toList();

  Future<void> load() =>
      runLoad(() async => plans = await _mealService.week(weekStart));

  void select(DateTime d) {
    selectedDate = d;
    notifyListeners();
  }

  void shiftWeek(int delta) {
    weekStart = weekStart.add(Duration(days: 7 * delta));
    selectedDate = weekStart;
    load();
  }

  Future<void> delete(int mealPlanId) => runSave(() async {
    await _mealService.deleteMealPlan(mealPlanId);
    plans.removeWhere((m) => m.id == mealPlanId);
  });
}

class MealPlanDetailViewModel extends BaseViewModel {
  MealPlanDetailViewModel(this._accountService, this._mealService, this._recipeService, this._shoppingService, this.mealPlan);
  final AccountService _accountService;
  final MealService _mealService;
  final RecipeService _recipeService;
  final ShoppingService _shoppingService;
  MealPlan mealPlan;
  Recipe? recipe;
  List<MealIngredient> ingredients = [];

  Future<void> load() => runLoad(() async {
    recipe = await _recipeService.getRecipe(mealPlan.recipeId);
    ingredients = await _mealService.ingredientsForMealPlan(mealPlan);
  });
  Future<void> delete(int mealPlanId) => runSave(() async {
    await _mealService.deleteMealPlan(mealPlanId);
  });

  Future<List<ShoppingSession>> incompleteShoppingSessions() async {
    final sessions = await _shoppingService.sessions();
    return sessions.items.where((s) => !s.done).toList();
  }
  Future<List<Member>> groupMembers() async {
    final group = await _accountService.group();
    return group.members;
  }
  Future<ShoppingSession?> addMissingItemsToShoppingSession({
    int? sessionId,
    String? newShoppingSessionName,
    String? assignToMember,
  }) => runSave(
    () => _mealService.addMissingToShopping(
      mealPlanId: mealPlan.id,
      sessionId: sessionId,
      newShoppingSessionName: newShoppingSessionName,
      assignToMember: assignToMember,
    ),
  );
}

class CreateMealPlanModalViewModel extends BaseViewModel {
  CreateMealPlanModalViewModel(this._mealService, this._recipeService);
  final MealService _mealService;
  final RecipeService _recipeService;

  List<Recipe> recipes = [];

  Future<void> loadRecipes() =>
      runLoad(() async => recipes = (await _recipeService.listRecipes()).items);

  Future<MealPlan> createMealPlan({
    required Recipe recipe,
    required DateTime date,
    required MealPeriod period,
  }) => runSave(
    () =>
        _mealService.createMealPlan(recipe: recipe, date: date, period: period),
  );
}
