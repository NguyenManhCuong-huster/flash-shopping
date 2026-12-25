import 'user.dart';
import 'user_service.dart';
import '../../core/base_view_model.dart';


class ProfileViewModel extends BaseViewModel {
  ProfileViewModel(this._userService);
  final UserService _userService;

  Future<void> save(ProfileSubmitData data) => runSave(
    () => _userService.updateProfile(
      name: data.name,
      username: data.username,
      language: data.language,
      timezone: data.timezone,
      image: data.image,
    ),
  );

  Future<String> changePassword(ChangePasswordSubmitData data) =>
      runSave(() => _userService.changePassword(data.currentPassword, data.newPassword));

  Future<void> deleteAccount() => runSave(_userService.deleteAccount);
}
