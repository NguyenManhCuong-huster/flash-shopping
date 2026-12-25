import 'dart:async';
import '../group/group_service.dart';
import '../../core/base_view_model.dart';
import '../../core/utils/validators.dart';
import '../fridge/fridge_item.dart';
import './shopping_service.dart';
import './shopping.dart';
import '../user/user.dart';

class ShoppingSessionViewModel extends BaseViewModel {
  ShoppingSessionViewModel(this._shoppingService, this._groupService);
  final ShoppingService _shoppingService;
  final GroupService _groupService;

  List<ShoppingSession> shoppingSessions = [];
  bool? isCompleted;
  bool isAssignedToMe = false;
  String query = '';
  int _page = 1;
  bool hasMore = false;

  Future<void> _fetchData() async {
    _page = 1;
    final r = await _shoppingService.sessions(
      done: isCompleted,
      assignedToMe: isAssignedToMe,
      query: query,
    );
    shoppingSessions = r.items;
    hasMore = r.hasMore;
  }

  Future<void> load() => runLoad(_fetchData);

  Future<void> refresh() async {
    try {
      await _fetchData();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadMore() async {
    if (!hasMore || loading) return;
    final r = await _shoppingService.sessions(
      done: isCompleted,
      assignedToMe: isAssignedToMe,
      page: ++_page,
      query: query,
    );
    shoppingSessions = [...shoppingSessions, ...r.items];
    hasMore = r.hasMore;
    notifyListeners();
  }

  void setCompleted(bool? value) {
    isCompleted = value;
    notifyListeners();
    load();
  }

  void toggle() {
    isAssignedToMe = !isAssignedToMe;
    notifyListeners();
    load();
  }

  Future<List<Member>> groupMembers() async =>
      (await _groupService.group()).members;

  Future<ShoppingSession> createSession(ShoppingSessionSubmitData data) =>
      runSave(() async {
        final created = await _shoppingService.createSession(
          name: data.name,
          assignToUsername: data.assignToUsername,
          note: data.note,
        );
        if (isCompleted != true) {
          shoppingSessions = [created, ...shoppingSessions];
          notifyListeners();
        }
        return created;
      });
}

class ShoppingSessionDetailViewModel extends BaseViewModel {
  ShoppingSessionDetailViewModel(
    this._shoppingService,
    this._groupService,
    this.shoppingSessionId,
  );
  final ShoppingService _shoppingService;
  final GroupService _groupService;
  final int shoppingSessionId;

  ShoppingSession? _shoppingSession;
  ShoppingSession? get shoppingSession => _shoppingSession;

  Future<void> _fetchData() async {
    _shoppingSession = await _shoppingService.getSession(shoppingSessionId);
  }
  Future<void> load() => runLoad(_fetchData);

  Future<List<Member>> groupMembers() async =>
      (await _groupService.group()).members;

  Future<void> updateSession(ShoppingSessionSubmitData data) =>
      runSave(() async {
        _shoppingSession = await _shoppingService.updateSession(
          _shoppingSession!,
          name: data.name,
          assignToUsername: data.assignToUsername,
          note: data.note,
        );
      });

  Future<ShoppingSession> duplicateSession(ShoppingSessionSubmitData data) =>
      runSave(
        () => _shoppingService.duplicateSession(
          _shoppingSession!,
          name: data.name,
          assignToUsername: data.assignToUsername,
          note: data.note,
        ),
      );

  Future<void> addItem(ShoppingItemSubmitData data) => runSave(() async {
    await _shoppingService.addItem(
      sessionId: shoppingSessionId,
      foodId: data.foodId,
      foodName: data.foodName,
      categoryId: data.categoryId,
      unitId: data.unitId,
      quantity: data.quantity,
      note: data.note,
    );
    _shoppingSession = await _shoppingService.getSession(shoppingSessionId);
  });

  Future<void> updateItem(int itemId, UpdateShoppingItemSubmitData data) =>
      runSave(() async {
        await _shoppingService.updateItem(
          shoppingSessionId,
          itemId,
          quantity: data.quantity,
          note: data.note,
        );
        _shoppingSession = await _shoppingService.getSession(shoppingSessionId);
      });

  Future<void> deleteItem(int itemId) => runSave(() async {
    await _shoppingService.deleteItem(shoppingSessionId, itemId);
    _shoppingSession = await _shoppingService.getSession(shoppingSessionId);
  });

  Future<void> purchaseItem(
    ShoppingItem item,
    ConfirmPurchasePendingItemSubmitData data,
  ) => runSave(() async {
    _shoppingSession = await _shoppingService.purchase(_shoppingSession!, [
      PurchaseItem(itemId: item.id, purchasedQuantity: data.quantity),
    ], newIdempotencyKey());
  });

  Future<void> addItemToFridge(
    ShoppingItem item,
    AddPurchasedItemSubmitData data,
  ) => runSave(() async {
    _shoppingSession = await _shoppingService.addPurchasedItemToFridge(
      sessionId: _shoppingSession!.id,
      itemId: item.id,
      useWithin: isoDate(data.useWithin),
      location: data.location.code,
      note: data.note,
      idempotencyKey: newIdempotencyKey(),
    );
  });

  Future<void> deleteSession() =>
      runSave(() => _shoppingService.deleteSession(_shoppingSession!.id));
}
