import '../../core/model_common.dart';
import 'meal_plan.dart';
import '../shopping/shopping.dart';
import '../../core/api_client.dart';
import '../../core/utils/validators.dart';

/// UC07, UC08, UC09: công thức, kế hoạch bữa ăn, gợi ý món.
class MealPlanRepository {
  MealPlanRepository(this._api);
  final ApiClient _api;

  // ---------- Kế hoạch bữa ăn ----------
  Future<List<MealPlan>> listMealPlans({
    required String from,
    required String to,
  }) async {
    final r = await _api.get('/meal', query: {'from': from, 'to': to});
    return asList(r.map['plans']).map(MealPlan.fromJson).toList();
  }

  Future<MealPlan> getMealPlan(int id) async {
    final r = await _api.get('/meal/$id');
    return MealPlan.fromJson(asJson(r.map['mealPlan']));
  }

  Future<MealPlan> createMealPlan({
    required int recipeId,
    required DateTime plannedAt,
    required String period,
  }) async {
    final r = await _api.post(
      '/meal',
      data: {
        'recipeId': recipeId,
        'plannedAt': isoDate(plannedAt),
        'mealPeriod': period,
      },
    );
    return MealPlan.fromJson(asJson(r.map['mealPlan']));
  }

  Future<MealPlan> updateMealPlan(
    int mealPlanId, {
    int? recipeId,
    DateTime? plannedAt,
    String? period,
  }) async {
    final r = await _api.put(
      '/meal/$mealPlanId',
      data: {
        if (recipeId != null) 'newRecipeId': recipeId,
        if (plannedAt != null) 'newTimestamp': isoDate(plannedAt),
        if (period != null) 'newMealPeriod': period,
      },
    );
    return MealPlan.fromJson(asJson(r.map['mealPlan']));
  }

  Future<void> deleteMealPlan(int mealPlanId) =>
      _api.delete('/meal/$mealPlanId');

  Future<List<MealIngredient>> ingredients({
    int? mealPlanId,
    String? date,
  }) async {
    final r = await _api.get(
      '/meal/ingredients',
      query: {'planId': mealPlanId, 'date': date},
    );
    return asList(r.map['ingredients']).map(MealIngredient.fromJson).toList();
  }

  /// Thêm nguyên liệu thiếu vào danh sách có sẵn (sessionId) hoặc danh sách mới. Trả null nếu không thiếu gì.
  Future<ShoppingSession?> addMissingToShopping({
    int? mealPlanId,
    DateTime? day,
    int? sessionId,
    String? newShoppingSessionName,
    String? assignToMember,
  }) async {
    if ((mealPlanId == null) == (day == null)) {
      throw ArgumentError('Provide exactly one of mealPlanId or day.');
    }

    final data = <String, dynamic>{
      if (mealPlanId != null) 'planId': mealPlanId,
      if (day != null) 'date': isoDate(day),
    };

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
    return r.map['session'] == null
        ? null
        : ShoppingSession.fromJson(asJson(r.map['session']));
  }
}
