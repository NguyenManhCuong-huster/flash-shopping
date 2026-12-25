import '../../core/model_common.dart';
import 'misc.dart';
import '../user/user.dart';
import '../food/food.dart';
import '../../core/api_client.dart';

/// UC06 thông báo + UC10 thống kê.
class InsightRepository {
  InsightRepository(this._api);
  final ApiClient _api;

  Future<({List<AppNotification> notifications, int unread, bool hasMore})> notifications({int page = 1, bool unreadOnly = false}) async {
    final r = await _api.get('/notification', query: {'page': page, 'limit': 30, 'unreadOnly': unreadOnly ? 'true' : null});
    final p = Paged.fromJson(r.map, 'notifications', AppNotification.fromJson);
    return (notifications: p.items, unread: toInt(r.map['unreadCount']), hasMore: p.hasMore);
  }

  Future<void> markRead({List<int>? ids}) => _api.put('/notification/read', data: ids == null ? {'all': true} : {'ids': ids});

  Future<StatsReport> stats(String from, String to) async => StatsReport.fromJson((await _api.get('/stats', query: {'from': from, 'to': to})).map);

  Future<Paged<StockEvent>> events(String from, String to, {String? type, int page = 1}) async {
    final r = await _api.get('/stats/events', query: {'from': from, 'to': to, 'type': type, 'page': page, 'limit': 50});
    return Paged.fromJson(r.map, 'events', StockEvent.fromJson);
  }
}

/// UC11 quản trị hệ thống.
class AdminRepository {
  AdminRepository(this._api);
  final ApiClient _api;

  Future<Paged<User>> users({String? q, int page = 1}) async =>
      Paged.fromJson((await _api.get('/admin/users', query: {'q': q, 'page': page})).map, 'users', User.fromJson);

  Future<void> updateUser(int userId, {bool? isActive, String? systemRole}) =>
      _api.put('/admin/users', data: {'userId': userId, if (isActive != null) 'isActive': isActive, if (systemRole != null) 'systemRole': systemRole});

  Future<Paged<AuditLog>> logs({String? action, String? source, int page = 1}) async =>
      Paged.fromJson((await _api.get('/admin/logs', query: {'action': action, 'source': source, 'page': page})).map, 'logs', AuditLog.fromJson);

  /// kind = category | unit
  Future<List<NamedItem>> catalog(String kind) async {
    final r = await _api.get('/admin/$kind');
    return asList(r.map[kind == 'category' ? 'categories' : 'units']).map(NamedItem.fromJson).toList();
  }

  Future<void> createCatalog(String kind, String name) => _api.post('/admin/$kind', data: kind == 'category' ? {'name': name} : {'unitName': name});
  Future<void> renameCatalog(String kind, String oldName, String newName) => _api.put('/admin/$kind', data: {'oldName': oldName, 'newName': newName});
  Future<void> deleteCatalog(String kind, String name) => _api.delete('/admin/$kind', data: kind == 'category' ? {'name': name} : {'unitName': name});
}