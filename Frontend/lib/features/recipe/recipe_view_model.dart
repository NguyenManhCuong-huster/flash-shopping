import 'dart:async';
import '../../core/base_view_model.dart';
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
      ingredients: data.ingredients,
      steps: data.steps,
    );
    recipe = updated;
    notifyListeners();
  });
  Future<void> deleteRecipe() => runSave(() => _recipeService.deleteRecipe(recipe));
}

class SuggestionsViewModel extends BaseViewModel {
  SuggestionsViewModel(this._recipeService);
  final RecipeService _recipeService;

  List<RecipeSuggestion> items = [];
  bool onlyCookable = false;

  Future<void> load() => runLoad(
    () async => items = await _recipeService.suggestions(onlyCookable: onlyCookable),
  );

  void toggle() {
    onlyCookable = !onlyCookable;
    load();
  }
}
