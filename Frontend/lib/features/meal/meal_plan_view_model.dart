import 'meal_service.dart';
import 'meal_plan.dart';
import '../group/group_service.dart';
import '../user/user.dart';
import '../shopping/shopping.dart';
import '../shopping/shopping_service.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_service.dart';
import '../../core/utils/format.dart';
import '../../core/base_view_model.dart';

class MealPlanViewModel extends BaseViewModel {
  MealPlanViewModel(this._mealService, this._recipeService);
  final MealPlanService _mealService;
  final RecipeService _recipeService;

  DateTime weekStart = _monday(DateTime.now());
  DateTime selectedDate = FormatUtils.dateOnly(DateTime.now());
  List<MealPlan> plans = [];

  static DateTime _monday(DateTime d) =>
      FormatUtils.dateOnly(d).subtract(Duration(days: d.weekday - 1));

  List<DateTime> get days =>
      List.generate(7, (i) => weekStart.add(Duration(days: i)));
  List<MealPlan> plansOf(DateTime day) => plans
<<<<<<< HEAD
      .where(
        (p) => FormatUtils.dateOnly(p.plannedAt) == FormatUtils.dateOnly(day),
      )
=======
      .where((p) => FormatUtils.dateOnly(p.date) == FormatUtils.dateOnly(day))
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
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

  /// Tạo công thức mới trước (nếu người dùng soạn ngay trong form) rồi lập kế hoạch bữa ăn.
  Future<void> createMealPlan(MealPlanSubmitData data) => runSave(() async {
    var recipeId = data.recipeId;
    final newRecipe = data.newRecipe;
    if (recipeId == null && newRecipe != null) {
      final created = await _recipeService.saveRecipe(
        name: newRecipe.name,
        description: newRecipe.description,
        cookingTimeMinutes: newRecipe.cookingTimeMinutes,
        servings: newRecipe.servings,
        ingredients: newRecipe.ingredients,
        steps: newRecipe.steps,
      );
      recipeId = created.id;
    }
    await _mealService.createMealPlan(
      recipeId: recipeId!,
      plannedAt: data.date,
      period: data.mealPeriod,
    );
    plans = await _mealService.week(weekStart);
  });

  Future<void> delete(int mealPlanId) => runSave(() async {
    await _mealService.deleteMealPlan(mealPlanId);
    plans.removeWhere((m) => m.id == mealPlanId);
  });
}

class MealPlanDetailViewModel extends BaseViewModel {
  MealPlanDetailViewModel(this._groupService, this._mealService, this._recipeService, this._shoppingService, this.mealPlan);
  final GroupService _groupService;
  final MealPlanService _mealService;
  final RecipeService _recipeService;
  final ShoppingService _shoppingService;
  MealPlan mealPlan;
  Recipe? recipe;

  List<MealIngredient> get ingredients => mealPlan.ingredients;

  Future<void> _fetch() async {
    mealPlan = await _mealService.mealPlan(mealPlan.id);
    final recipeId = mealPlan.recipeId;
    recipe = recipeId == null ? null : await _recipeService.getRecipe(recipeId);
  }

  Future<void> load() => runLoad(_fetch);

  Future<void> delete(int mealPlanId) => runSave(() async {
    await _mealService.deleteMealPlan(mealPlanId);
  });

  Future<void> updateRecipe(RecipeSubmitData data) => runSave(() async {
    await _recipeService.saveRecipe(
      recipe: recipe,
      name: data.name,
      description: data.description,
      cookingTimeMinutes: data.cookingTimeMinutes,
      servings: data.servings,
      ingredients: data.ingredients,
      steps: data.steps,
    );
    await _fetch();
    notifyListeners();
  });

  Future<List<ShoppingSession>> incompleteShoppingSessions() async {
    final sessions = await _shoppingService.sessions();
    return sessions.items.where((s) => !s.done).toList();
  }
  Future<List<Member>> groupMembers() async {
    final group = await _groupService.group();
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
