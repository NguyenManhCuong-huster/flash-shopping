import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../features/group/group_service.dart';
import '../features/user/user_service.dart';
import '../features/admin/admin_service.dart';
import '../features/ai/ai_service.dart';
import '../features/ai/ai_repository.dart';
import '../features/auth/reset_password_view_model.dart';
import '../features/stats/insight_service.dart';
import '../features/meal/meal_service.dart';
import '../features/fridge/fridge_item_service.dart';
import '../features/recipe/recipe_service.dart';
import '../features/notifications/media_resolver.dart';
import '../features/food/food_service.dart';
import '../features/auth/session_service.dart';
import '../features/shopping/shopping_service.dart';
import '../core/settings_store.dart';
import '../core/theme_service.dart';
import '../core/token_store.dart';
import '../core/api_client.dart';
import '../features/auth/auth_repository.dart';
import '../features/food/food_repository.dart';
import '../features/fridge/fridge_item_repository.dart';
import '../features/group/group_repository.dart';
import '../features/meal/meal_plan_repository.dart';
import '../features/recipe/recipe_repository.dart';
import '../features/notifications/misc_repository.dart';
import '../features/shopping/shopping_repository.dart';
import '../features/diet/diet_repository.dart';
import '../features/diet/diet_service.dart';

/// Điểm lắp ráp đối tượng: tạo ApiClient, kho lưu phiên, repository, service rồi cung cấp cho cây widget.
/// Không chứa quy tắc nghiệp vụ. View/ViewModel chỉ nhận Service (tầng nghiệp vụ), không nhận Repository.
Future<List<SingleChildWidget>> createDependencies() async {
  final settings = SettingsStore();
  try {
    await settings.load();
  } catch (e) {
    // Nếu không load được cài đặt (ví dụ shared_preferences lỗi), dùng giá trị mặc định
    debugPrint('SettingsStore.load error: $e');
  }
  final tokens = TokenStore();
  try {
    await tokens.load();
  } catch (e) {
    // Nếu không load được secure storage (ví dụ Android không có keystore), coi như chưa có session
    debugPrint('TokenStore.load error: $e');
  }

  final api = ApiClient(settings, tokens);

  final authRepo = AuthRepository(api, tokens);
  final session = SessionService(authRepo, api, settings);
  final themeService = ThemeService(settings);

  return [
    ChangeNotifierProvider<SessionService>.value(value: session),
    ChangeNotifierProvider<ThemeService>.value(value: themeService),
    ChangeNotifierProvider<InsightService>(create: (_) => InsightService(InsightRepository(api))),
    Provider<MediaResolver>.value(value: MediaResolver(api)),
    Provider<GroupService>.value(value: GroupService(GroupRepository(api), session)),
    Provider<UserService>.value(value: UserService(authRepo, session)),
    ChangeNotifierProvider<ResetPasswordViewModel>.value(
      value: ResetPasswordViewModel(UserService(authRepo, session)),
    ),
    Provider<FoodService>.value(value: FoodService(FoodRepository(api))),
    Provider<FridgeItemService>.value(value: FridgeItemService(FridgeItemRepository(api))),
    Provider<ShoppingService>.value(value: ShoppingService(ShoppingRepository(api))),
    Provider<MealPlanService>.value(value: MealPlanService(MealPlanRepository(api))),
    Provider<RecipeService>.value(value: RecipeService(RecipeRepository(api))),
    Provider<AdminService>.value(value: AdminService(AdminRepository(api))),
    Provider<AiService>.value(value: AiService(AiRepository(api))),
    Provider<DietService>.value(value: DietService(DietRepository(api))),
  ];
}
