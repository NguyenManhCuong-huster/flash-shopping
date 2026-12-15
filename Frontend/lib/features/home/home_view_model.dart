import '../../core/base_view_model.dart';
import '../../core/model_common.dart';
import '../../core/utils/mock_data.dart';
import '../../core/utils/format.dart';
import '../ai/admin_ai_service.dart';
import '../ai/ai.dart';
import '../auth/session_service.dart';
import '../food/food_service.dart';
import '../meal/meal_service.dart';
import '../shopping/shopping_service.dart';
import '../food/food.dart';
import '../meal/meal_plan.dart';
import '../shopping/shopping.dart';

class HomePageViewModel extends BaseViewModel {
  HomePageViewModel(
    this._foodService,
    this._mealService,
    this._shoppingService,
    this._aiService,
    this._sessionService,
  );
  final FoodService _foodService;
  final MealPlanService _mealService;
  final ShoppingService _shoppingService;
  final AiService _aiService;
  final SessionService _sessionService;
  // Lấy userId từ session để load dữ liệu cá nhân.
  // int userId = 1;
  FridgeSummary summary = const FridgeSummary();
  List<FridgeItem> expiring = MockData.getFridgeItemsExpiringSoon();
  List<MealPlan> mealPlans = [];
  List<ShoppingSession> shoppingSessions = [];
  List<AiSuggestion> suggestions = [];

  Future<void> load() => runLoad(() async {
    final today = DateTime.now();
    final results = await Future.wait([
      _foodService.fridge(expiringDays: 3),
      _mealService.week(today),
      _shoppingService.sessions(assignedToMe: true),
      if (_sessionService.isLeader) _aiService.suggestions(),
    ]);
    final fridge = results[0] as FridgeResult;
    summary = fridge.summary;
    expiring = fridge.items.take(5).toList();
    mealPlans = (results[1] as List<MealPlan>)
        .where((m) => FormatUtils.dateOnly(m.plannedAt) == FormatUtils.dateOnly(today))
        .toList();
    shoppingSessions = (results[2] as Paged<ShoppingSession>).items;
    suggestions = results.length > 3 ? results[3] as List<AiSuggestion> : [];
  });

  Future<int> accept(AiSuggestion s) => runSave(() => _aiService.acceptSuggestion(s));
  Future<void> dismiss(AiSuggestion s) => runSave(() async {
    await _aiService.dismissSuggestion(s);
    suggestions.remove(s);
  });
}