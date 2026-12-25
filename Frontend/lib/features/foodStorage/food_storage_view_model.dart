import '../shopping/shopping_service.dart';
import '../shopping/shopping.dart';
import '../../core/base_view_model.dart';
import 'dart:async';
import '../../core/utils/validators.dart';
import '../food/food.dart';
import '../food/food_service.dart';
import '../fridge/fridge_item.dart';

/// ViewModel quản lý kho thực phẩm đã mua (chưa vào tủ lạnh).
/// Tải danh sách các mục mua sắm có status 'bought' nhưng chưa có fridge_item liên kết.
class FoodStorageViewModel extends BaseViewModel {
  FoodStorageViewModel(this._shoppingService, this._foodService);
  final ShoppingService _shoppingService;
  final FoodService _foodService;

  List<ShoppingSession> sessions = [];
  List<ShoppingItem> purchasedItems = [];
  List<NamedItem> categories = [];
  Future<List<ShoppingSession>> _loadSessions() async {
    final sessions = <ShoppingSession>[];
    var page = 1;

    while (true) {
      final result = await _shoppingService.sessions(done: null, page: page);
      sessions.addAll(result.items);
      if (!result.hasMore) break;
      page++;
    }

    return sessions;
  }

  Future<void> load() => runLoad(() async {
    final (loadedSessions, loadedCategories) = await (
      _loadSessions(),
      _foodService.categories(),
    ).wait;

    sessions = loadedSessions;
    purchasedItems = loadedSessions
        .expand((session) => session.shoppingItems)
        .where((item) => item.status == ShoppingStatus.bought)
        .toList();
    categories = loadedCategories;
  });

  Future<void> addItemToFridge(
    ShoppingItem item,
    AddPurchasedItemSubmitData data,
  ) => runSave(() async {
    await _shoppingService.addPurchasedItemToFridge(
      sessionId: item.sessionId,
      itemId: item.id,
      useWithin: isoDate(data.useWithin),
      location: data.location.code,
      note: data.note,
      idempotencyKey: newIdempotencyKey(),
    );
  });
}
