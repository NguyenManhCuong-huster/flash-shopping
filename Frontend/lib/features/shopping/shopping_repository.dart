import '../../core/model_common.dart';
import 'shopping.dart';
import '../../core/api_client.dart';

/// UC03, UC04: phiên mua sắm, mặt hàng cần mua, xác nhận mua, nhập tủ lạnh.
/// API REST: /shopping/sessions[/:sessionId[/items[/:itemId]|/purchases]].
/// Lưu ý: backend đọc sessionId / itemId từ BODY nên gửi kèm cả trong body lẫn URL.
class ShoppingRepository {
  ShoppingRepository(this._api);
  final ApiClient _api;

  ShoppingSession _session(ApiResponse r) =>
      ShoppingSession.fromJson(asJson(r.map['session']));

  Future<Paged<ShoppingSession>> sessions({
    String? status,
    bool assignedToMe = false,
    String query = '',
    int page = 1,
  }) async {
    final r = await _api.get(
      '/shopping/sessions',
      query: {
        'status': status,
        'assignedToMe': assignedToMe ? 'true' : null,
        'query': query,
        'page': page,
        'limit': 20,
      },
    );
    return Paged.fromJson(r.map, 'sessions', ShoppingSession.fromJson);
  }

  Future<ShoppingSession> getShoppingSession(int shoppingSessionId) async =>
      _session(await _api.get('/shopping/sessions/$shoppingSessionId'));

  Future<ShoppingSession> createSession({
    required String name,
    String? assignToUsername,
    String? note,
  }) async => _session(
    await _api.post(
      '/shopping/sessions',
      data: {'name': name, 'assignToUsername': assignToUsername, 'note': note},
    ),
  );

  Future<ShoppingSession> duplicateSession(
    int sessionId, {
    required String name,
    String? assignToUsername,
    String? note,
  }) async => _session(
    await _api.post(
      '/shopping/sessions/$sessionId/duplicate',
      data: {'name': name, 'assignToUsername': assignToUsername, 'note': note},
    ),
  );

  /// Backend không cho bỏ giao bằng chuỗi rỗng => chỉ gửi khi có người mới.
  Future<ShoppingSession> updateSession(
    int sessionId, {
    String? name,
    String? assignToUsername,
    String? note,
  }) async => _session(
    await _api.patch(
      '/shopping/sessions/$sessionId',
      data: {
        if (name != null) 'newName': name,
        if (assignToUsername != null) 'newAssignToUsername': assignToUsername,
        if (note != null) 'newNote': note,
      },
    ),
  );

  Future<void> deleteSession(int sessionId) =>
      _api.delete('/shopping/sessions/$sessionId');

  /// Thêm MỘT mặt hàng. Thực phẩm chưa có trong nhóm: gửi foodName + categoryId + unitId để backend tạo luôn.
  Future<ItemBatchResult> addItem({
    required int sessionId,
    required int? foodId,
    required String foodName,
    required int? categoryId,
    required int? unitId,
    required double quantity,
    String? note,
  }) async {
    await _api.post(
      '/shopping/sessions/$sessionId/items',
      data: {
        'foodId': foodId,
        'foodName': foodName,
        'categoryId': categoryId,
        'unitId': unitId,
        'quantity': quantity,
        if (note != null) 'note': note,
      },
    );
    return const ItemBatchResult(1, [], null);
  }

  Future<void> updateItem(
    int sessionId,
    int itemId, {
    double? quantity,
    String? note,
  }) => _api.patch(
    '/shopping/sessions/$sessionId/items/$itemId',
    data: {
      if (quantity != null) 'newQuantity': quantity,
      if (note != null) 'newNote': note,
    },
  );

  Future<void> deleteItem(int sessionId, int itemId) =>
      _api.delete('/shopping/sessions/$sessionId/items/$itemId');

  /// Xác nhận mua: gửi lại cùng [idempotencyKey] khi thử lại sẽ không cộng tồn kho lần 2 (NFR10).
  Future<ShoppingSession> purchase(
    int sessionId,
    List<PurchaseItem> items,
    String idempotencyKey,
  ) async {
    final r = await _api.post(
      '/shopping/sessions/$sessionId/purchases',
      data: {'items': items.map((i) => i.toJson()).toList()},
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return _session(r);
  }

  Future<ShoppingSession> addPurchasedItemToFridge(
    int sessionId, {
    required int itemId,
    required String useWithin,
    required String location,
    String? note,
    required String idempotencyKey,
  }) async {
    final r = await _api.post(
      '/fridge/items/from-purchase',
      data: {
        'sessionId': sessionId,
        'itemId': itemId,
        'useWithin': useWithin,
        'location': location,
        if (note != null) 'note': note,
      },
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return _session(r);
  }
}
