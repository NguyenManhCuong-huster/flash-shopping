import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'misc.dart';
import '../fridge/fridge_item_detail_page.dart';
import '../shopping/shopping_session_detail_page.dart';
import '../group/group_page.dart';
import '../recipe/recipe_detail_page.dart';
import '../recipe/recipe_service.dart';
import '../meal/meal_plan_lists_page.dart';
import '../meal/meal_plan_detail_page.dart';
import '../meal/meal_service.dart';
import '../../core/api_client.dart';
import '../../core/widgets/widgets_common.dart';

/// Router tập trung logic điều hướng từ thông báo -> trang chi tiết.
/// Thêm loại mới chỉ cần thêm case vào switch này, không chạm vào UI item.
class NotificationRouter {
  /// Tải dữ liệu đích; lỗi API (vd. bản ghi đã bị xóa) được báo cho người dùng thay vì mở trang trống.
  static Future<T?> _load<T>(BuildContext context, Future<T> Function() fetch) async {
    try {
      return await fetch();
    } on ApiException catch (e) {
      if (context.mounted) showToastMessage(context, e.message, error: true);
      return null;
    }
  }

  /// Mở trang chi tiết tương ứng với [notification].
  /// Nếu loại không có routeName (ví dụ: 'other') thì không làm gì.
  static Future<void> navigateTo(
    BuildContext context,
    AppNotification notification,
  ) async {
    // Không có trang chuyên biệt (routeName == null) -> chỉ đánh dấu đã đọc, không mở trang.
    if (notification.type.routeName == null || !context.mounted) return;

    switch (notification.type) {
      case NotificationType.fridgeItemExpiring:
      case NotificationType.fridgeItemExpired:
        final id = notification.fridgeItemId;
        if (id != null && context.mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FridgeItemDetailPage(fridgeItemId: id),
            ),
          );
        }
        break;

      case NotificationType.shoppingSessionReminder:
        final sessionId = notification.shoppingSessionId;
        if (sessionId != null && context.mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShoppingSessionDetailPage(sessionId: sessionId),
            ),
          );
        } else if (context.mounted) {
          // Không có id cụ thể -> mở trang danh sách phiên mua sắm hiện tại
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ShoppingSessionDetailPage(sessionId: 1),
            ),
          );
        }
        break;

      case NotificationType.group:
        if (context.mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const GroupPage(),
            ),
          );
        }
        break;

      case NotificationType.recipe:
        final recipeId = notification.recipeId;
        if (recipeId != null && context.mounted) {
          final recipeService = context.read<RecipeService>();
          final recipe = await _load(context, () => recipeService.getRecipe(recipeId));
          if (recipe != null && context.mounted) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipe: recipe),
              ),
            );
          }
        }
        break;

      case NotificationType.mealPlan:
        final mealPlanId = notification.mealPlanId;
        if (mealPlanId != null && context.mounted) {
          final mealService = context.read<MealPlanService>();
          final mealPlan = await _load(context, () => mealService.mealPlan(mealPlanId));
          if (mealPlan != null && context.mounted) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MealPlanDetailPage(mealPlan: mealPlan),
              ),
            );
          }
        } else if (context.mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MealPlanListPage(),
            ),
          );
        }
        break;

      case NotificationType.other:
        // Không có trang đích chi tiết -> không navigate
        break;
    }
  }
}

