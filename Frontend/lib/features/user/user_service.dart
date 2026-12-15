import 'dart:io';

import 'user.dart';
import '../auth/auth_repository.dart';
import '../auth/session_service.dart';

/// UC01 (đăng ký, xác minh), UC12 (hồ sơ, mật khẩu) và UC02 (nhóm gia đình).
class UserService {
  UserService(this._authRepo, this._sessionService);
  final AuthRepository _authRepo;
  final SessionService _sessionService;

  // Đăng ký
  Future<String> register(
    String email,
    String username,
    String password,
    String name,
  ) => _authRepo.register(
    email: email.trim(),
    username: username.trim(),
    password: password,
    name: name.trim(),
  );
  Future<String?> sendVerificationCode(String email) =>
      _authRepo.sendVerificationCode(email.trim());
  Future<String> verify(String code, String confirmToken) =>
      _authRepo.verifyEmail(code.trim(), confirmToken);

  // Quên mật khẩu
  Future<String> sendPasswordResetCode(String email) =>
      _authRepo.sendPasswordResetCode(email.trim());
  Future<String> verifyPasswordResetCode(String code, String resetToken) =>
      _authRepo.verifyPasswordResetCode(code.trim(), resetToken);
  Future<String> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) => _authRepo.resetPassword(
    email: email.trim(),
    token: token,
    newPassword: newPassword,
  );

  Future<User> updateProfile({
    String? name,
    String? username,
    String? language,
    String? timezone,
    File? image,
  }) async {
    final u = await _authRepo.updateProfile(
      name: name,
      username: username,
      language: language,
      timezone: timezone,
      image: image,
    );
    _sessionService.updateUser(u);
    return u;
  }

  Future<String> changePassword(String oldPassword, String newPassword) =>
      _authRepo.changePassword(oldPassword, newPassword);

  Future<void> deleteAccount() async {
    await _authRepo.deleteAccount();
    await _sessionService.logout();
  }
}
