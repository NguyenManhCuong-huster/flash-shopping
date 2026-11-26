import 'package:di_cho_tien_loi/features/recipe/recipe.dart';

import '../../core/model_common.dart';
import '../shopping/shopping.dart';
import '../../core/api_client.dart';

/// UC07, UC08, UC09: công thức, kế hoạch bữa ăn, gợi ý món.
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

  Future<Recipe> createRecipe({
    required String name,
    required String description,
    required List<RecipeIngredient> ingredients,
    required List<RecipeStep> steps,
  }) async {
    final r = await _api.post(
      '/recipe',
      data: {
        'name': name,
        'description': description,
        'ingredients': ingredients
            .map((i) => {'foodId': i.foodId, 'quantity': i.quantity})
            .toList(),
        'steps': steps
            .map(
              (s) => {
                'stepNumber': s.stepNumber,
                'title': s.title,
                'description': s.description,
              },
            )
            .toList(),
      },
    );
    return Recipe.fromJson(asJson(r.map['recipe']));
  }

  Future<Recipe> updateRecipe(
    int id, {
    String? name,
    String? description,
    List<RecipeIngredient>? ingredients,
    List<RecipeStep>? steps,
  }) async {
    final r = await _api.put(
      '/recipe',
      data: {
        'recipeId': id,
        if (name != null) 'newName': name,
        if (description != null) 'newDescription': description,
        if (ingredients != null)
          'newIngredients': ingredients
              .map((i) => {'foodId': i.foodId, 'quantity': i.quantity})
              .toList(),
        if (steps != null)
          'newSteps': steps
              .map(
                (s) => {
                  'stepNumber': s.stepNumber,
                  'title': s.title,
                  'description': s.description,
                },
              )
              .toList(),
      },
    );
    return Recipe.fromJson(asJson(r.map['recipe']));
  }

  Future<void> deleteRecipe(int id) =>
      _api.delete('/recipe', data: {'recipeId': id});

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
