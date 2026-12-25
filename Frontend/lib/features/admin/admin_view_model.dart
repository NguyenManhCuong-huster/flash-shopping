import 'package:flutter/foundation.dart';

import '../../core/api_client.dart';
import 'admin_service.dart';
import '../food/food.dart';
import '../notifications/misc.dart';
import '../user/user.dart';

class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this._adminService);

  final AdminService _adminService;

  List<User> _users = const [];
  bool _usersLoading = false;
  String? _usersError;
  String _userQuery = '';
  int _usersRequest = 0;

  final Map<String, List<NamedItem>> _catalogs = {};
  final Map<String, bool> _catalogLoading = {};
  final Map<String, String?> _catalogErrors = {};
  final Map<String, int> _catalogRequests = {};

  final List<AuditLog> _logs = [];
  bool _logsLoading = false;
  bool _logsHasMore = true;
  String? _logsError;
  String? _logsSource;
  int _logsPage = 0;
  int _logsRequest = 0;
  int _savingCount = 0;
  bool _disposed = false;

  List<User> get users => List.unmodifiable(_users);
  bool get usersLoading => _usersLoading;
  String? get usersError => _usersError;

  bool get saving => _savingCount > 0;

  List<AuditLog> get logs => List.unmodifiable(_logs);
  bool get logsLoading => _logsLoading;
  bool get logsHasMore => _logsHasMore;
  String? get logsError => _logsError;
  String? get logsSource => _logsSource;

  List<NamedItem> catalogItems(String kind) =>
      List.unmodifiable(_catalogs[kind] ?? const <NamedItem>[]);
  bool catalogLoading(String kind) => _catalogLoading[kind] ?? false;
  String? catalogError(String kind) => _catalogErrors[kind];

  Future<void> loadUsers({String? query}) async {
    if (query != null) _userQuery = query;
    final request = ++_usersRequest;
    _usersLoading = true;
    _usersError = null;
    notifyListeners();

    try {
      final result = await _adminService.users(q: _userQuery);
      if (request != _usersRequest) return;
      _users = result.items;
    } catch (error) {
      if (request != _usersRequest) return;
      _usersError = _errorMessage(error);
    } finally {
      if (request == _usersRequest) {
        _usersLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> setUserActive(User user, bool active) => _save(() async {
    await _adminService.setActive(user, active);
    await loadUsers();
  });

  Future<void> setUserAdmin(User user, bool isAdmin) => _save(() async {
    await _adminService.setAdmin(user, isAdmin);
    await loadUsers();
  });

  Future<void> loadCatalog(String kind) async {
    final request = (_catalogRequests[kind] ?? 0) + 1;
    _catalogRequests[kind] = request;
    _catalogLoading[kind] = true;
    _catalogErrors[kind] = null;
    notifyListeners();

    try {
      final items = await _adminService.catalog(kind);
      if (_catalogRequests[kind] != request) return;
      _catalogs[kind] = items;
    } catch (error) {
      if (_catalogRequests[kind] != request) return;
      _catalogErrors[kind] = _errorMessage(error);
    } finally {
      if (_catalogRequests[kind] == request) {
        _catalogLoading[kind] = false;
        notifyListeners();
      }
    }
  }

  Future<void> createCatalog(String kind, String name) => _save(() async {
    await _adminService.createCatalog(kind, name);
    await loadCatalog(kind);
  });

  Future<void> renameCatalog(String kind, String oldName, String newName) =>
      _save(() async {
        await _adminService.renameCatalog(kind, oldName, newName);
        await loadCatalog(kind);
      });

  Future<void> deleteCatalog(String kind, String name) => _save(() async {
    await _adminService.deleteCatalog(kind, name);
    await loadCatalog(kind);
  });

  Future<void> setLogSource(String? source) async {
    ++_logsRequest;
    _logsSource = source;
    _logs.clear();
    _logsPage = 0;
    _logsHasMore = true;
    _logsLoading = false;
    _logsError = null;
    notifyListeners();
    await loadMoreLogs();
  }

  Future<void> loadMoreLogs() async {
    if (_logsLoading || !_logsHasMore) return;

    final request = _logsRequest;
    _logsLoading = true;
    _logsError = null;
    notifyListeners();

    try {
      final result = await _adminService.logs(
        source: _logsSource,
        page: _logsPage + 1,
      );
      if (request != _logsRequest) return;
      _logsPage = result.page;
      _logsHasMore = result.hasMore;
      _logs.addAll(result.items);
    } catch (error) {
      if (request != _logsRequest) return;
      _logsError = _errorMessage(error);
    } finally {
      if (request == _logsRequest) {
        _logsLoading = false;
        notifyListeners();
      }
    }
  }

  Future<T> _save<T>(Future<T> Function() action) async {
    _savingCount++;
    notifyListeners();
    try {
      return await action();
    } finally {
      _savingCount--;
      notifyListeners();
    }
  }

  String _errorMessage(Object error) =>
      error is ApiException ? error.message : 'Đã xảy ra lỗi: $error';

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
