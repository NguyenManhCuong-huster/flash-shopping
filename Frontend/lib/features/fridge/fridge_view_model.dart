import 'dart:async';
import '../food/food.dart';
import '../food/food_service.dart';
import '../../core/base_view_model.dart';

class FridgeItemsViewModel extends BaseViewModel {
  FridgeItemsViewModel(this._foodService);
  final FoodService _foodService;

  List<FridgeItem> fridgeItems = [];
  FridgeSummary summary = const FridgeSummary();
  StorageLocation? location;
  bool onlyExpiring = false;
  String query = '';
  int _page = 1;
  int _totalPages = 1;

  Future<void> load() => runLoad(() async {
    _page = 1;
    final result = await _foodService.fridge(
      query: query,
      location: location,
      expiringDays: onlyExpiring ? 3 : null,
    );
    fridgeItems = result.items;
    summary = result.summary;
    _totalPages = result.totalPages;
  });

  /// Tải cuộn: 50 mục mỗi lần (NFR08).
  Future<void> loadMore() async {
    if (_page >= _totalPages || loading) return;
    final result = await _foodService.fridge(
      query: query,
      location: location,
      expiringDays: onlyExpiring ? 3 : null,
      page: ++_page,
    );
    fridgeItems = [...fridgeItems, ...result.items];
    notifyListeners();
  }

  void setLocation(StorageLocation? l) {
    location = l;
    load();
  }

  void toggleExpiring() {
    onlyExpiring = !onlyExpiring;
    load();
  }
}

class FridgeItemDetailViewModel extends BaseViewModel {
  FridgeItemDetailViewModel(this._foodService, this.fridgeItemId);
  final FoodService _foodService;
  final int fridgeItemId;

  FridgeItem? _fridgeItem;
  bool removed = false;
  FridgeItem? get fridgeItem => _fridgeItem;

  Future<void> load() => runLoad(
    () async => _fridgeItem = await _foodService.fridgeItem(fridgeItemId),
  );

  /// Trả về true nếu đã dùng hết (mục bị xóa khỏi tủ).
  Future<bool> consume(ConsumeFridgeItemSubmitData data) => runSave(() async {
    final updatedFridgeItem = await _foodService.consume(
      _fridgeItem!,
      data.quantity,
      discard: data.discard,
      note: data.note,
    );
    if (updatedFridgeItem == null) {
      removed = true;
      return true;
    }
    _fridgeItem = updatedFridgeItem;
    return false;
  });
  
  // Future<void> add({
  //   required Food food,
  //   required double quantity,
  //   required DateTime expiry,
  //   required StorageLocation location,
  //   String? note,
  // }) => runSave(
  //   () => _pantry.addToFridge(
  //     foodName: food.name,
  //     quantity: quantity,
  //     expiry: expiry,
  //     location: location,
  //     note: note,
  //   ),
  // );

  Future<void> update(FridgeItem item, FridgeItemSubmitData data) => runSave(
    () => _foodService.updateFridgeItem(
      item,
      useWithin: data.useWithin,
      location: data.location,
      note: data.note,
    ),
  );
  Future<void> delete() => runSave(() async {
    await _foodService.removeFromFridge(fridgeItem!);
    removed = true;
  });
}
