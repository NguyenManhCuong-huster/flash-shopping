import '../../core/model_common.dart';
import 'shopping.dart';
import '../../core/api_client.dart';

/// UC03, UC04: phiên mua sắm, mặt hàng cần mua, xác nhận mua, nhập tủ lạnh.
/// API REST: /shopping/sessions[/:sessionId[/items[/:itemId]|/purchases]].
/// Lưu ý: backend đọc sessionId / itemId từ BODY nên gửi kèm cả trong body lẫn URL.
class ShoppingRepository {
  ShoppingRepository(this._api);
  final ApiClient _api;

<<<<<<< HEAD
  ShoppingSession _session(ApiResponse r) =>
      ShoppingSession.fromJson(asJson(r.map['session']));
=======
  ShoppingSession _session(ApiResponse r) => ShoppingSession.fromJson(asJson(r.map['session']));
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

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

<<<<<<< HEAD
  Future<ShoppingSession> getShoppingSession(int shoppingSessionId) async =>
      _session(await _api.get('/shopping/sessions/$shoppingSessionId'));
=======
  Future<ShoppingSession> session(int id) async => _session(await _api.get('/shopping/sessions/$id'));
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

  Future<ShoppingSession> createSession({
    required String name,
    String? assignToUsername,
    String? note,
  }) async => _session(
    await _api.post(
      '/shopping/sessions',
<<<<<<< HEAD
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
=======
      data: {
        'name': name,
        if (assignToUsername != null && assignToUsername.isNotEmpty) 'assignToUsername': assignToUsername,
        if (note != null && note.isNotEmpty) 'note': note,
      },
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    ),
  );

  /// Backend không cho bỏ giao bằng chuỗi rỗng => chỉ gửi khi có người mới.
  Future<ShoppingSession> updateSession(
    int sessionId, {
    String? name,
    String? assignToUsername,
    String? note,
<<<<<<< HEAD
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
=======
  }) async {
    final data = <String, dynamic>{
      'sessionId': sessionId,
      if (name != null) 'newName': name,
      if (assignToUsername != null && assignToUsername.isNotEmpty) 'newAssignToUsername': assignToUsername,
      if (note != null) 'newNote': note,
    };
    if (data.length == 1) return session(sessionId); // không có gì thay đổi
    return _session(await _api.patch('/shopping/sessions/$sessionId', data: data));
  }

  Future<void> deleteSession(int sessionId) =>
      _api.delete('/shopping/sessions/$sessionId', data: {'sessionId': sessionId});
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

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
<<<<<<< HEAD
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
=======
        'sessionId': sessionId,
        if (foodId != null) 'foodId': foodId,
        if (foodId == null) 'foodName': foodName,
        if (foodId == null && categoryId != null) 'categoryId': categoryId,
        if (foodId == null && unitId != null) 'unitId': unitId,
        'quantity': quantity,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
    return ItemBatchResult(1, const [], await session(sessionId));
  }

  Future<void> updateItem(int sessionId, int itemId, {double? quantity, String? foodName}) => _api.patch(
    '/shopping/sessions/$sessionId/items/$itemId',
    data: {
      'itemId': itemId,
      if (quantity != null) 'newQuantity': quantity,
      if (foodName != null) 'newFoodName': foodName,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    },
  );

  Future<void> deleteItem(int sessionId, int itemId) =>
<<<<<<< HEAD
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
=======
      _api.delete('/shopping/sessions/$sessionId/items/$itemId', data: {'itemId': itemId});

  /// Xác nhận mua: gửi lại cùng [idempotencyKey] khi thử lại sẽ không ghi nhận lần 2 (NFR10).
  Future<ShoppingSession> purchase(int sessionId, List<PurchaseItem> items, String idempotencyKey) async {
    final r = await _api.post(
      '/shopping/sessions/$sessionId/purchases',
      data: {'sessionId': sessionId, 'items': items.map((i) => i.toJson()).toList()},
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return _session(r);
  }

<<<<<<< HEAD
  Future<ShoppingSession> addPurchasedToFridge(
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
=======
  /// Nhập các mặt hàng đã mua vào tủ lạnh: items = [{itemId, useWithin, location, note?}].
  Future<ShoppingSession> addPurchasedToFridge(int sessionId, List<Json> items, String idempotencyKey) async {
    final r = await _api.post(
      '/fridge/items/from-purchase',
      data: {'sessionId': sessionId, 'items': items},
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return _session(r);
  }
}
