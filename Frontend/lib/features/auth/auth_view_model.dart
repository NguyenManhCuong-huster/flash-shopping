import '../user/user_service.dart';
import './session_service.dart';
import '../../core/api_client.dart';
import '../../core/base_view_model.dart';
/// Kết quả đăng nhập: thành công, hoặc cần xác minh email trước.
sealed class LoginOutcome {}

class LoginOk extends LoginOutcome {}

class LoginNeedsVerify extends LoginOutcome {
  LoginNeedsVerify(this.email, this.confirmToken);
  final String email;
  final String? confirmToken;
}

class AuthViewModel extends BaseViewModel {
  AuthViewModel(this._session, this._account);
  final SessionService _session;
  final UserService _account;

  String get serverUrl => _session.serverUrl;
  Future<void> setServerUrl(String url) => _session.setServerUrl(url);

  Future<LoginOutcome> login(String username, String password) => runSave(() async {
        try {
          await _session.login(username, password);
          return LoginOk();
        } on ApiException catch (e) {
          if (e.code == '00044') {
            // Email chưa xác minh: gửi mã mới rồi chuyển sang màn nhập OTP
            String? token;
            try {
              token = await _account.sendVerificationCode(username);
            } on ApiException {
              token = null;
            }
            return LoginNeedsVerify(username.trim(), token);
          }
          rethrow;
        }
      });

  Future<String> register(String email, String username, String password, String name) => runSave(() => _account.register(email, username, password, name));
  Future<String> verify(String code, String token) => runSave(() => _account.verify(code, token));
  Future<String?> resend(String email) => runSave(() => _account.sendVerificationCode(email));
}
