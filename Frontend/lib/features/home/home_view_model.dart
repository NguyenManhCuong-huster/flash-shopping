import '../../core/base_view_model.dart';
import '../../core/model_common.dart';
<<<<<<< HEAD
import '../../core/utils/mock_data.dart';
import '../../core/utils/format.dart';
=======
import '../../core/utils/validators.dart';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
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
<<<<<<< HEAD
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
=======
  final FoodService _pantry;
  final MealService _meals;
  final ShoppingService _shopping;
  final AiService _ai;
  final SessionService _session;
  FridgeSummary summary = const FridgeSummary();
  List<FridgeItem> expiring = [];
  List<MealPlan> todayMeals = [];
  List<ShoppingSession> myLists = [];
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
  List<AiSuggestion> suggestions = [];

  Future<void> load() => runLoad(() async {
    final today = DateTime.now();
    final results = await Future.wait([
<<<<<<< HEAD
      _foodService.fridge(expiringDays: 3),
      _mealService.week(today),
      _shoppingService.sessions(assignedToMe: true),
      if (_sessionService.isLeader) _aiService.suggestions(),
=======
      _pantry.fridge(expiringDays: 3),
      _meals.week(today),
      // Mọi phiên đang mở của nhóm (không chỉ phiên giao cho tôi) để thẻ "Cần mua" phản ánh cả nhà
      _shopping.sessions(),
      if (_session.isLeader) _ai.suggestions(),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    ]);
    final fridge = results[0] as FridgeResult;
    summary = fridge.summary;
    expiring = fridge.items.take(5).toList();
<<<<<<< HEAD
    mealPlans = (results[1] as List<MealPlan>)
        .where((m) => FormatUtils.dateOnly(m.plannedAt) == FormatUtils.dateOnly(today))
=======
    todayMeals = (results[1] as List<MealPlan>)
        .where((m) => isoDate(m.date) == isoDate(today))
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
        .toList();
    shoppingSessions = (results[2] as Paged<ShoppingSession>).items;
    suggestions = results.length > 3 ? results[3] as List<AiSuggestion> : [];
  });

<<<<<<< HEAD
  Future<int> accept(AiSuggestion s) => runSave(() => _aiService.acceptSuggestion(s));
=======
  /// Mặt hàng chưa mua trong các phiên đang mở của nhóm.
  List<ShoppingItem> get pendingItems => myLists.expand((s) => s.pendingItems).toList();

  Future<int> accept(AiSuggestion s) => runSave(() => _ai.acceptSuggestion(s));
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
  Future<void> dismiss(AiSuggestion s) => runSave(() async {
    await _aiService.dismissSuggestion(s);
    suggestions.remove(s);
  });
}