import 'package:di_cho_tien_loi/features/recipe/recipe.dart';

import '../../core/model_common.dart';
import '../shopping/shopping.dart';
import '../../core/api_client.dart';

class RecipeRepository {
  RecipeRepository(this._api);
  final ApiClient _api;

  // ---------- Công thức ----------
  Future<Paged<Recipe>> recipes({String? q, int? foodId, int page = 1}) async {
    final r = await _api.get(
      '/recipe',
      query: {'q': q, 'foodId': foodId, 'page': page, 'limit': 20},
    );
    return Paged.fromJson(r.map, 'recipes', Recipe.fromJson);
  }

  Future<Recipe> recipe(int id) async =>
      Recipe.fromJson(asJson((await _api.get('/recipe/$id')).map['recipe']));

  List<Map<String, dynamic>> _ingredientsJson(List<RecipeIngredient> ingredients) =>
      ingredients
          .map((i) => {
                'foodId': i.foodId,
                'quantity': i.quantity,
                'isMainIngredient': i.isMainIngredient,
              })
          .toList();

  List<Map<String, dynamic>> _stepsJson(List<RecipeStep> steps) => steps
      .map((s) => {
            'stepNumber': s.stepNumber,
            'title': s.title,
            'description': s.description,
          })
      .toList();

  Future<Recipe> createRecipe({
    required String name,
    required String description,
    int? cookingTimeMinutes,
    int? servings,
    required List<RecipeIngredient> ingredients,
    required List<RecipeStep> steps,
  }) async {
    final r = await _api.post(
      '/recipe',
      data: {
        'name': name,
        'description': description,
        if (cookingTimeMinutes != null) 'cookingTimeMinutes': cookingTimeMinutes,
        if (servings != null) 'servings': servings,
        'ingredients': _ingredientsJson(ingredients),
        'steps': _stepsJson(steps),
      },
    );
    return Recipe.fromJson(asJson(r.map['recipe']));
  }

  Future<Recipe> updateRecipe(
    int id, {
    String? name,
    String? description,
    int? cookingTimeMinutes,
    int? servings,
    List<RecipeIngredient>? ingredients,
    List<RecipeStep>? steps,
  }) async {
    final r = await _api.put(
      '/recipe/$id',
      data: {
        if (name != null) 'newName': name,
        if (description != null) 'newDescription': description,
        if (cookingTimeMinutes != null) 'newCookingTimeMinutes': cookingTimeMinutes,
        if (servings != null) 'newServings': servings,
        if (ingredients != null) 'newIngredients': _ingredientsJson(ingredients),
        if (steps != null) 'newSteps': _stepsJson(steps),
      },
    );
    return Recipe.fromJson(asJson(r.map['recipe']));
  }

  Future<void> deleteRecipe(int id) => _api.delete('/recipe/$id');

  Future<List<RecipeSuggestion>> suggestions({
    bool onlyCookable = false,
  }) async {
    final r = await _api.get(
      '/recipe/suggest',
      query: {'onlyCookable': onlyCookable ? 'true' : null},
    );
    return asList(r.map['suggestions']).map(RecipeSuggestion.fromJson).toList();
  }
}
