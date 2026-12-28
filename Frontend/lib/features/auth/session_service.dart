import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../core/push_notification_service.dart';
import '../../core/settings_store.dart';
import '../user/user.dart';
import '../../core/api_client.dart';
import '../auth/auth_repository.dart';

enum SessionStatus { unknown, loggedOut, loggedIn }

/// Trạng thái phiên đăng nhập và vai trò hiện tại (dùng để ẩn/hiện thao tác theo quyền).
/// Giao diện chỉ ẩn thao tác không phù hợp; backend vẫn kiểm tra quyền cho mọi yêu cầu.
class SessionService extends ChangeNotifier {
  SessionService(this._authRepository, this._api, this._settings) {
    _api.onSessionExpired = () {
      if (_status == SessionStatus.loggedIn) {
        expiredMessage = 'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.';
        _setLoggedOut();
      }
    };
  }

  final AuthRepository _authRepository;
  final ApiClient _api;

  /// Lỗi kết nối máy chủ gần nhất (null = kết nối được). Màn đăng nhập hiển thị trạng thái này.
  String? connectionError;
  final SettingsStore _settings;
  SessionStatus _status = SessionStatus.unknown;
  User? _user;
  String? expiredMessage;

  /// Địa chỉ máy chủ API (đổi được ở màn hình đăng nhập).
  String get serverUrl => _settings.baseUrl;
  Future<void> setServerUrl(String url) => _settings.setBaseUrl(url);

  SessionStatus get status => _status;
  User? get user => _user;
  /// Có nhóm gia đình thực sự (không phải nhóm cá nhân ngầm). Dùng để hiển thị trang Nhóm gia đình.
  bool get hasFamilyGroup => _user?.group != null && !(_user?.group?.isPersonal ?? false);

  /// Có bất kỳ nhóm nào (cá nhân hoặc gia đình). Mọi user đã đăng nhập đều có ít nhất một nhóm cá nhân.
  bool get hasAnyGroup => _user?.group != null;
  bool get isLeader => _user?.group?.isLeader ?? false;
  bool get isSystemAdmin => _user?.isSystemAdmin ?? false;

  /// Kiểm tra kết nối tới máy chủ; cập nhật [connectionError].
  Future<bool> checkConnection() async {
    connectionError = await _api.ping();
    notifyListeners();
    return connectionError == null;
  }

  /// Khởi động: kiểm tra máy chủ -> kiểm tra phiên -> tải hồ sơ. Chỉ vào app khi cả ba đều thành công;
  /// mọi trường hợp còn lại về màn đăng nhập (kèm lý do). Token được giữ lại khi chỉ là lỗi mạng.
  Future<void> restore() async {
    try {
      if (!await checkConnection()) {
        expiredMessage = 'Không kết nối được máy chủ. $connectionError';
        _setLoggedOut(force: true);
        return;
      }
      if (!_authRepository.hasSession) {
        _setLoggedOut(force: true);
        return;
      }
      _user = await _authRepository.me();
      _status = SessionStatus.loggedIn;
      notifyListeners();
      unawaited(PushNotificationService.instance.syncToken(_authRepository));
    } on ApiException catch (e) {
      // Lỗi mạng giữa chừng: về đăng nhập; phiên hết hạn / tài khoản bị khóa: cũng về đăng nhập
      expiredMessage = e.network ? 'Không kết nối được máy chủ. ${e.message}' : e.message;
      if (e.network) connectionError = e.message;
      _setLoggedOut(force: true);
    } catch (e) {
      // Lỗi không xác định (ví dụ secure storage, network stack): coi như chưa đăng nhập
      if (_status != SessionStatus.loggedOut) _setLoggedOut();
    }
  }

  Future<void> login(String username, String password) async {
    final tokens = await _authRepository.login(username.trim(), password);
    _user = tokens.user;
    _status = SessionStatus.loggedIn;
    expiredMessage = null;
    await refreshProfile();
    unawaited(PushNotificationService.instance.syncToken(_authRepository));
  }

  /// Tải lại hồ sơ + nhóm + vai trò (sau khi tạo/rời nhóm, đổi trưởng nhóm...).
  Future<void> refreshProfile() async {
    _user = await _authRepository.me();
    notifyListeners();
  }

  void updateUser(User u) {
    _user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    await PushNotificationService.instance.clearToken(_authRepository);
    await _authRepository.logout();
    _setLoggedOut();
  }

  void _setLoggedOut({bool force = false}) {
    _user = null;
    final changed = _status != SessionStatus.loggedOut;
    _status = SessionStatus.loggedOut;
    if (changed || force) notifyListeners();
  }
}
