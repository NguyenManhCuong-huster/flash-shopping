import 'dart:async';
import '../../core/base_view_model.dart';
import 'fridge_item.dart';
import 'fridge_item_service.dart';

class FridgeItemsViewModel extends BaseViewModel {
  FridgeItemsViewModel(this._fridgeItemService);
  final FridgeItemService _fridgeItemService;

  List<FridgeItem> fridgeItems = [];
  FridgeSummary summary = const FridgeSummary();
  StorageLocation? location;
  bool onlyExpiring = false;
  String query = '';
  int _page = 1;
  int _totalPages = 1;

  Future<void> _fetchData() async {
    _page = 1;
    final result = await _fridgeItemService.fridge(
      query: query,
      location: location,
      expiringDays: onlyExpiring ? 3 : null,
      page: _page,
    );
    fridgeItems = result.items;
    summary = result.summary;
    _totalPages = result.totalPages;
  }

  Future<void> load() => runLoad(_fetchData);

  Future<void> refresh() async {
    try {
      await _fetchData();
      notifyListeners();
    } catch (_) {
    }
  }

  /// Tải cuộn: 50 mục mỗi lần (NFR08).
  Future<void> loadMore() async {
    if (_page >= _totalPages || loading) return;
    final result = await _fridgeItemService.fridge(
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
  FridgeItemDetailViewModel(this._fridgeItemService, this.fridgeItemId);
  final FridgeItemService _fridgeItemService;
  final int fridgeItemId;

  FridgeItem? _fridgeItem;
  bool removed = false;
  FridgeItem? get fridgeItem => _fridgeItem;

  FridgeItem get _loadedItem {
    final item = _fridgeItem;
    if (item == null) throw StateError('Thực phẩm chưa được tải.');
    return item;
  }
  Future<void> _fetchData() async {
    _fridgeItem = await _fridgeItemService.fridgeItem(fridgeItemId);
  }
  Future<void> load() => runLoad(_fetchData);

  Future<void> refresh() async {
    try {
      await _fetchData();
      notifyListeners();
    } catch (_) {
    }
  }

  /// Trả về true nếu đã dùng hết (mục bị xóa khỏi tủ).
  Future<bool> consume(ConsumeFridgeItemSubmitData data) => runSave(() async {
    final updatedFridgeItem = await _fridgeItemService.consume(
      _loadedItem,
      data.quantity,
      discard: data.discard,
    );
    if (updatedFridgeItem == null) {
      removed = true;
      return true;
    }
    _fridgeItem = updatedFridgeItem;
    return false;
  });
  

  Future<void> update(FridgeItem item, FridgeItemSubmitData data) => runSave(
    () => _fridgeItemService.updateFridgeItem(
      item,
      useWithin: data.useWithin,
      location: data.location,
      note: data.note,
    ),
  );
  Future<void> delete() => runSave(() async {
    await _fridgeItemService.removeFromFridge(_loadedItem);
    removed = true;
  });
}
