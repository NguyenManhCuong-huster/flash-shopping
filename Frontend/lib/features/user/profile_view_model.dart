import 'dart:io';
import 'user_service.dart';
import '../../core/base_view_model.dart';

/// Dữ liệu form hồ sơ cá nhân: chỉ chứa các trường đã thay đổi (null = giữ nguyên).
class ProfileSubmitData {
  const ProfileSubmitData({
    this.name,
    this.username,
    this.language,
    this.timezone,
    this.image,
  });
  final String? name;
  final String? username;
  final String? language;
  final String? timezone;
  final File? image;

  bool get isEmpty =>
      name == null &&
      username == null &&
      language == null &&
      timezone == null &&
      image == null;
}

class ProfileViewModel extends BaseViewModel {
  ProfileViewModel(this._account);
  final UserService _account;

  Future<void> save(ProfileSubmitData data) => runSave(
    () => _account.updateProfile(
      name: data.name,
      username: data.username,
      language: data.language,
      timezone: data.timezone,
      image: data.image,
    ),
  );

  Future<String> changePassword(String oldP, String newP) =>
      runSave(() => _account.changePassword(oldP, newP));

  Future<void> deleteAccount() => runSave(_account.deleteAccount);
}
