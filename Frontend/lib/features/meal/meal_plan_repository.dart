import '../../core/model_common.dart';
import 'meal_plan.dart';
import '../shopping/shopping.dart';
import '../../core/api_client.dart';

/// UC07, UC08, UC09: công thức, kế hoạch bữa ăn, gợi ý món.
class MealPlanRepository {
  MealPlanRepository(this._api);
  final ApiClient _api;

  // ---------- Kế hoạch bữa ăn ----------
  Future<List<MealPlan>> mealPlans({
    required String from,
    required String to,
  }) async {
    final r = await _api.get('/meal', query: {'from': from, 'to': to});
    return asList(r.map['mealPlans']).map(MealPlan.fromJson).toList();
  }

  Future<MealPlan> mealPlan(int id) async {
    final r = await _api.get('/meal/$id');
    return MealPlan.fromJson(asJson(r.map['plan']));
  }

  Future<MealPlan> createMealPlan({
    required int recipeId,
    required String date,
    required String period,
  }) async {
    final r = await _api.post(
      '/meal',
      data: {'recipeId': recipeId, 'timestamp': date, 'period': period},
    );
    return MealPlan.fromJson(asJson(r.map['plan']));
  }

  Future<MealPlan> updateMealPlan(
    int mealPlanId, {
    String? name,
    String? foodName,
    String? date,
    String? meal,
  }) async {
    final r = await _api.put(
      '/meal',
      data: {
        'planId': mealPlanId,
        if (name != null) 'newName': name,
        if (foodName != null) 'newFoodName': foodName,
        if (date != null) 'newTimestamp': date,
        if (meal != null) 'newName': meal,
      },
    );
    return MealPlan.fromJson(asJson(r.map['plan']));
  }

  Future<void> deleteMealPlan(int mealPlanId) =>
      _api.delete('/meal', data: {'mealPlanId': mealPlanId});

  Future<List<MealIngredient>> ingredients({int? planId, String? date}) async {
    final r = await _api.get(
      '/meal/ingredients',
      query: {'planId': planId, 'date': date},
    );
    return asList(r.map['ingredients']).map(MealIngredient.fromJson).toList();
  }

  /// Thêm nguyên liệu thiếu vào danh sách có sẵn (sessionId) hoặc danh sách mới. Trả null nếu không thiếu gì.
  Future<ShoppingSession?> addMissingToShopping({
    required int mealPlanId,
    int? sessionId,
    String? newShoppingSessionName,
    String? assignToMember,
  }) async {
    final data = <String, dynamic>{'planId': mealPlanId};

    if (sessionId != null) {
      data['sessionId'] = sessionId;
    } else {
      if (newShoppingSessionName != null && newShoppingSessionName.isNotEmpty) {
        data['newListName'] = newShoppingSessionName;
      }
      if (assignToMember != null && assignToMember.isNotEmpty) {
        data['assignToUsername'] = assignToMember;
      }
    }

    final r = await _api.post('/meal/missing-to-shopping', data: data);
    return r.map['list'] == null
        ? null
        : ShoppingSession.fromJson(asJson(r.map['list']));
  }
}
