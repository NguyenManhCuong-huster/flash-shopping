import '../../core/base_view_model.dart';
import '../../core/utils/validators.dart';
import './shopping.dart';
import './shopping_service.dart';

class PurchaseViewModel extends BaseViewModel {
  PurchaseViewModel(this._shoppingService, this.shoppingSession) {
    for (final t in shoppingSession.pendingItems) {
      drafts[t.id] = PurchaseItem(itemId: t.id, purchasedQuantity: t.quantity);
      selected.add(t.id);
    }
  }

  final ShoppingService _shoppingService;
  final ShoppingSession shoppingSession;
  final Map<int, PurchaseItem> drafts = {};
  final Set<int> selected = {};

  /// Khóa chống lặp sinh MỘT lần cho lượt xác nhận này; thử lại sau lỗi mạng dùng lại đúng khóa
  /// nên backend trả kết quả cũ thay vì cộng tồn kho lần 2 (NFR10). Đổi nội dung thì sinh khóa mới.
  String _key = newIdempotencyKey();

  void toggle(int itemId) {
    selected.contains(itemId) ? selected.remove(itemId) : selected.add(itemId);
    _key = newIdempotencyKey();
    notifyListeners();
  }

  void changed() {
    _key = newIdempotencyKey();
    notifyListeners();
  }

  Future<ShoppingSession> submit() => runSave(
    () => _shoppingService.purchase(shoppingSession, [
      for (final id in selected) drafts[id]!,
    ], _key),
  );
}
