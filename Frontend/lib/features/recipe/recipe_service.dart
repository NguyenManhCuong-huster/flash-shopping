import '../../core/model_common.dart';
import 'recipe.dart';
import 'recipe_repository.dart';

class RecipeService {
  RecipeService(this._repo);
  final RecipeRepository _repo;

  // ---------- Công thức ----------
  Future<Paged<Recipe>> listRecipes({String? q, int page = 1}) => _repo.recipes(q: q, page: page);
  Future<Recipe> getRecipe(int id) => _repo.recipe(id);

  Future<Recipe> saveRecipe({
    Recipe? recipe,
    required String name,
    required String description,
    int? cookingTimeMinutes,
    int? servings,
    required List<RecipeIngredient> ingredients,
    required List<RecipeStep> steps,
  }) {
    if (recipe == null) {
      return _repo.createRecipe(
        name: name.trim(),
        description: description.trim(),
        cookingTimeMinutes: cookingTimeMinutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
      );
    }
    return _repo.updateRecipe(
      recipe.id,
      name: name.trim(),
      description: description.trim(),
      cookingTimeMinutes: cookingTimeMinutes,
      servings: servings,
      ingredients: ingredients,
      steps: steps,
    );
  }

  Future<void> deleteRecipe(int recipeId) => _repo.deleteRecipe(recipeId);

  Future<List<RecipeSuggestion>> suggestions({bool onlyCookable = false}) =>
      _repo.suggestions(onlyCookable: onlyCookable);

  /// Mỗi dòng cách làm -> một đoạn <p>; ký tự HTML được thoát.
  static String instructionsToHtml(String text) {
    String esc(String s) => s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
    return text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .map((l) => '<p>${esc(l)}</p>')
        .join();
  }

  /// HTML công thức (đã được backend làm sạch) -> văn bản để hiển thị/sửa.
  static String htmlToText(String? html) {
    if (html == null) return '';
    return html
        .replaceAll(
          RegExp(r'</(p|li|h\d|blockquote)>', caseSensitive: false),
          '\n',
        )
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
