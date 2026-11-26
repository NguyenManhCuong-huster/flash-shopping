import 'dart:io';

import '../../core/model_common.dart';
import 'food.dart';
import 'food_repository.dart';
import '../../core/utils/validators.dart';

/// Thực phẩm + tủ lạnh (UC05). Lưu đệm danh mục/đơn vị vì ít thay đổi.
class FoodService {
  FoodService(this._repo);
  final FoodRepository _repo;

  List<NamedItem>? _categories;
  List<NamedItem>? _units;

  Future<List<NamedItem>> categories({bool refresh = false}) async =>
      (!refresh && _categories != null)
      ? _categories!
      : (_categories = (await _repo.categories()).toList());
  Future<List<NamedItem>> units({bool refresh = false}) async =>
      (!refresh && _units != null) ? _units! : (_units = (await _repo.units()).toList());

  Future<Paged<Food>> listFoods({String? q, int? categoryId, int page = 1}) =>
      _repo.foods(q: q, categoryId: categoryId, page: page);
  Future<Food> getFood(int id) => _repo.food(id);

  Future<Food> saveFood({
    Food? food,
    required String name,
    required String category,
    required String unit,
  }) {
    if (food == null) {
      return _repo.createFood(
        name: name.trim(),
        category: category,
        unit: unit,
      );
    }
    return _repo.updateFood(
      name: food.name,
      newName: (name.trim() != food.name) ? name.trim() : null,
      newCategory: category != food.category.name ? category : null,
      newUnit: unit != food.unit.name ? unit : null,
    );
  }

  Future<void> deleteFood(Food food) => _repo.deleteFood(food.name);

  // ---------- Tủ lạnh ----------
  Future<FridgeResult> fridge({
    String? query,
    StorageLocation? location,
    int? expiringDays,
    int page = 1,
  }) => _repo.fridge(
    query: query,
    location: location?.code,
    expiringDays: expiringDays,
    page: page,
  );

  Future<FridgeItem> fridgeItem(int id) => _repo.fridgeItem(id);

  Future<FridgeItem> addToFridge({
    required String foodName,
    required double quantity,
    required DateTime expiry,
    required StorageLocation location,
    String? note,
  }) => _repo.addToFridge(
    foodName: foodName,
    quantity: quantity,
    useWithin: isoDate(expiry),
    location: location.code,
    note: note?.trim(),
  );

  /// Gửi kèm version: nếu người khác đã sửa trước, backend trả 00523 để người dùng tải lại.
  Future<FridgeItem> updateFridgeItem(
    FridgeItem item, {
    DateTime? useWithin,
    StorageLocation? location,
    String? note,
  }) => _repo.updateFridgeItem(
    itemId: item.id,
    version: item.version,
    useWithin: useWithin == null ? null : isoDate(useWithin),
    location: location != item.location ? location?.code : null,
    note: note != item.note ? (note ?? '') : null,
  );

  Future<void> removeFromFridge(FridgeItem item) =>
      _repo.deleteFridgeItem(item.id);

  /// Ghi nhận dùng hoặc bỏ đi (trừ tồn trong một giao dịch ở backend).
  Future<FridgeItem?> consume(
    FridgeItem item,
    double quantity, {
    bool discard = false,
    String? note,
  }) => _repo.consume(
    itemId: item.id,
    quantity: quantity,
    type: discard ? 'discard' : 'consume',
    version: item.version,
    note: note,
  );
}
