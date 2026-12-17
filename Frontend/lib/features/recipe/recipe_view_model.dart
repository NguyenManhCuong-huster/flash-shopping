import 'dart:async';
import '../../core/base_view_model.dart';
import '../diet/diet.dart';
import '../diet/diet_service.dart';
import 'recipe.dart';
import 'recipe_service.dart';

class RecipesViewModel extends BaseViewModel {
  RecipesViewModel(this._recipeService);
  final RecipeService _recipeService;

  List<Recipe> recipes = [];
  String query = '';
  int _page = 1;
  bool hasMore = false;

  Future<void> load() => runLoad(() async {
    _page = 1;
    final r = await _recipeService.listRecipes(q: query);
    recipes = r.items;
    hasMore = r.hasMore;
  });

  Future<void> loadMore() async {
    if (!hasMore || loading) return;
    final r = await _recipeService.listRecipes(q: query, page: ++_page);
    recipes = [...recipes, ...r.items];
    hasMore = r.hasMore;
    notifyListeners();
  }

  Future<void> createRecipe(RecipeSubmitData data) => runSave(() async {
    final created = await _recipeService.saveRecipe(
      name: data.name,
      description: data.description,
      cookingTimeMinutes: data.cookingTimeMinutes,
      servings: data.servings,
      ingredients: data.ingredients,
      steps: data.steps,
    );
    recipes = [created, ...recipes];
    notifyListeners();
  });
}

class RecipeDetailViewModel extends BaseViewModel {
  RecipeDetailViewModel(this._recipeService, Recipe initialRecipe)
    : recipe = initialRecipe;
  final RecipeService _recipeService;
  Recipe recipe;

  Future<void> load() => runLoad(() async {
    recipe = await _recipeService.getRecipe(recipe.id);
    notifyListeners();
  });

  Future<void> createRecipe(RecipeSubmitData data) => runSave(() async {
    final created = await _recipeService.saveRecipe(
      name: data.name,
      description: data.description,
      cookingTimeMinutes: data.cookingTimeMinutes,
      servings: data.servings,
      ingredients: data.ingredients,
      steps: data.steps,
    );
    recipe = created;
    notifyListeners();
  });
  Future<void> updateRecipe(RecipeSubmitData data) => runSave(() async {
    final updated = await _recipeService.saveRecipe(
      recipe: recipe,
      name: data.name,
      description: data.description,
      cookingTimeMinutes: data.cookingTimeMinutes,
      servings: data.servings,
      ingredients: data.ingredients,
      steps: data.steps,
    );
    recipe = updated;
    notifyListeners();
  });
  Future<void> deleteRecipe() => runSave(() => _recipeService.deleteRecipe(recipe));
}

/// Tìm công thức cho form chọn công thức (cung cấp bởi trang gọi form).
class RecipePickerViewModel extends BaseViewModel {
  RecipePickerViewModel(this._recipeService);
  final RecipeService _recipeService;

  List<Recipe> pickerRecipes = [];
  String pickerQuery = '';

  Future<void> searchPicker(String q) => runLoad(() async {
    pickerQuery = q.trim();
    final result = await _recipeService.listRecipes(q: pickerQuery);
    pickerRecipes = result.items;
  });
}

class RecipeSuggestionsViewModel extends BaseViewModel {
  RecipeSuggestionsViewModel(
    this._recipeService,
    this._dietService, {
    required this.hasFamilyGroup,
  });
  final RecipeService _recipeService;
  final DietService _dietService;
  final bool hasFamilyGroup;

  // --- Gợi ý theo tủ lạnh ---
  List<RecipeSuggestion> recipes = [];
  bool onlyCookable = false;

  // --- Gợi ý theo chế độ ăn ---
  List<DietType> dietTypes = [];
  List<String> selectedDiets = [];
  DietEvaluation? evaluation;
  bool hideIncompatible = false;
  bool evaluating = false;
  String? evaluateError;

  List<DietRecipeEvaluation> get dietRecipes => (evaluation?.recipes ?? [])
      .where((r) => !hideIncompatible || r.verdict != DietVerdict.avoid)
      .toList();

  String dietNameOf(String code) => dietTypes
      .firstWhere(
        (p) => p.code == code,
        orElse: () => DietType(
          code: code,
          name: code,
          kind: DietKind.other,
          summary: '',
        ),
      )
      .name;

  Future<void> load() => runLoad(() async {
    recipes = await _recipeService.suggestions(onlyCookable: onlyCookable);
    dietTypes = await _dietService.dietTypes();
    if (hasFamilyGroup) {
      final group = await _dietService.groupDiets();
      selectedDiets = [...group.profilesInUse];
    } else {
      final me = await _dietService.myDiet();
      selectedDiets = [...me.profiles];
    }
    await _evaluateDiets();
  });

  void toggle() {
    onlyCookable = !onlyCookable;
    load();
  }

  void toggleDiet(String code) {
    selectedDiets = selectedDiets.contains(code)
        ? selectedDiets.where((c) => c != code).toList()
        : [...selectedDiets, code];
    notifyListeners();
    _evaluateDiets();
  }

  void toggleHideIncompatible() {
    hideIncompatible = !hideIncompatible;
    notifyListeners();
  }

  Future<void> _evaluateDiets() async {
    if (selectedDiets.isEmpty) {
      evaluation = null;
      notifyListeners();
      return;
    }
    evaluating = true;
    evaluateError = null;
    notifyListeners();
    try {
      evaluation = await _dietService.evaluateRecipes(selectedDiets);
    } catch (e) {
      evaluateError = e.toString();
    } finally {
      evaluating = false;
      notifyListeners();
    }
  }

  Future<void> retryEvaluate() => _evaluateDiets();
}
