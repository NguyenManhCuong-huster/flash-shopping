import '../../core/model_common.dart';
import 'fridge_item.dart';
import 'fridge_item_repository.dart';
import '../../core/utils/validators.dart';

/// Thực phẩm + tủ lạnh (UC05). Lưu đệm danh mục/đơn vị vì ít thay đổi.
class FridgeItemService {
  FridgeItemService(this._repo);
  final FridgeItemRepository _repo;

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
