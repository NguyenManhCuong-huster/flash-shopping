import 'package:flutter/foundation.dart';

import '../../core/settings_store.dart';
import '../user/user.dart';
import '../../core/api_client.dart';
import '../auth/auth_repository.dart';

enum SessionStatus { unknown, loggedOut, loggedIn }

/// Trạng thái phiên đăng nhập và vai trò hiện tại (dùng để ẩn/hiện thao tác theo quyền).
/// Giao diện chỉ ẩn thao tác không phù hợp; backend vẫn kiểm tra quyền cho mọi yêu cầu.
class SessionService extends ChangeNotifier {
  SessionService(this._authRepo, ApiClient api, this._settings) {
    api.onSessionExpired = () {
      if (_status == SessionStatus.loggedIn) {
        expiredMessage = 'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.';
        _setLoggedOut();
      }
    };
  }

  final AuthRepository _authRepo;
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

  /// Khôi phục phiên khi mở ứng dụng.
  Future<void> restore() async {
    try {
      if (!_authRepo.hasSession) {
        if (_status != SessionStatus.loggedOut) _setLoggedOut();
        return;
      }
      _user = await _authRepo.me();
      if (_status != SessionStatus.loggedIn) {
        _status = SessionStatus.loggedIn;
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (e.network) {
        // Mất mạng: vẫn giữ phiên, thử lại sau
        if (_status != SessionStatus.loggedIn) {
          _status = SessionStatus.loggedIn;
          notifyListeners();
        }
      } else {
        if (_status != SessionStatus.loggedOut) _setLoggedOut();
      }
    } catch (e) {
      // Lỗi không xác định (ví dụ secure storage, network stack): coi như chưa đăng nhập
      if (_status != SessionStatus.loggedOut) _setLoggedOut();
    }
  }

  Future<void> login(String username, String password) async {
    final tokens = await _authRepo.login(username.trim(), password);
    _user = tokens.user;
    _status = SessionStatus.loggedIn;
    expiredMessage = null;
    await refreshProfile();
  }

  /// Tải lại hồ sơ + nhóm + vai trò (sau khi tạo/rời nhóm, đổi trưởng nhóm...).
  Future<void> refreshProfile() async {
    _user = await _authRepo.me();
    notifyListeners();
  }

  void updateUser(User u) {
    _user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authRepo.logout();
    _setLoggedOut();
  }

void _setLoggedOut() {
  _user = null;
  final changed = _status != SessionStatus.loggedOut; 
  _status = SessionStatus.loggedOut;
  if (changed) notifyListeners();
}
}
