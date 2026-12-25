import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import 'user_service.dart';
import '../auth/session_service.dart';
import '../../core/utils/validators.dart';
import 'user.dart';
import 'profile_view_model.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/custom_dropdown_field.dart';

const _timezones = [
  'Asia/Ho_Chi_Minh',
  'Asia/Bangkok',
  'Asia/Singapore',
  'Asia/Tokyo',
  'Asia/Seoul',
  'Europe/London',
  'Europe/Paris',
  'America/New_York',
  'Australia/Sydney',
  'UTC',
];

/// UC12 - Quản lý tài khoản cá nhân.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => ProfileViewModel(c.read<UserService>()),
    child: const _ProfileView(),
  );
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();
  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _currentPassword;
  late final TextEditingController _newPassword;
  late String _selectedLanguage;
  late String _selectedTimezone;
  File? _image;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;

  @override
  void initState() {
    super.initState();
    final user = context.read<SessionService>().user!;
    _name = TextEditingController(text: user.name);
    _username = TextEditingController(text: user.username);
    _currentPassword = TextEditingController();
    _newPassword = TextEditingController();
    _selectedLanguage = user.language.code;
    _selectedTimezone = user.timezone;
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (x != null) setState(() => _image = File(x.path));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final u = context.read<SessionService>().user!;
    final vm = context.read<ProfileViewModel>();
    final name = _name.text.trim() != u.name ? _name.text.trim() : null;
    final username = _username.text.trim() != (u.username ?? '')
        ? _username.text.trim()
        : null;
    final language = _selectedLanguage != u.language.code
        ? _selectedLanguage
        : null;
    final timezone = _selectedTimezone != u.timezone ? _selectedTimezone : null;
    final submitData = ProfileSubmitData(
      name: name,
      username: username,
      language: language,
      timezone: timezone,
      image: _image,
    );
    if (submitData.isEmpty) {
      return showToastMessage(context, 'Không có thay đổi nào để lưu');
    }
    await runAction(
      context,
      () => vm.save(submitData),
      success: 'Đã lưu hồ sơ',
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final user = context.watch<SessionService>().user!;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(vm),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: [_buildForm(context, user, vm)]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ProfileViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          Text(
            'Chỉnh sửa hồ sơ',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.rotateCcwKey,
            onTap: () async {
              final submitData =
                  await showBaseModalDialog<ChangePasswordSubmitData>(
                    context: context,
                    title: 'Đổi mật khẩu',
                    subtitle:
                        'Vui lòng nhập mật khẩu hiện tại và mật khẩu mới của bạn',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomTextFormField(
                          labelText: 'Mật khẩu hiện tại',
                          controller: _currentPassword,
                          obscureText: _obscureCurrentPassword,
                          suffixIcon: _obscureCurrentPassword ? LucideIcons.eye : LucideIcons.eyeOff,
                          suffixIconOnTap: () => setState(() => _obscureCurrentPassword = !_obscureCurrentPassword),
                        ),
                        const SizedBox(height: 16),
                        CustomTextFormField(
                          labelText: 'Mật khẩu mới',
                          controller: _newPassword,
                          obscureText: _obscureNewPassword,
                          suffixIcon: _obscureNewPassword ? LucideIcons.eye : LucideIcons.eyeOff,
                          suffixIconOnTap: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
                        ),
                      ],
                    ),
                    onConfirm: (_) async {
                      final currentPassword = _currentPassword.text.trim();
                      final newPassword = _newPassword.text.trim();
                      if (currentPassword.isEmpty || newPassword.isEmpty) {
                        return;
                      }
                      if (newPassword == currentPassword) {
                        return;
                      }
                      if (!context.mounted) return;
                      Navigator.pop(
                        context,
                        ChangePasswordSubmitData(
                          currentPassword: currentPassword,
                          newPassword: newPassword,
                        ),
                      );
                    },
                  );
              if (submitData == null || !context.mounted) return;

              await runAction(
                context,
                () async {
                  await vm.changePassword(submitData);
                  return true;
                },
                success:
                    'Đổi mật khẩu thành công. Các thiết bị khác đã bị đăng xuất.',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, user, ProfileViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Form(
        key: _form,
        child: Column(
          children: [
            Center(
              child: GestureDetector(
                onTap: _pick,
                child: Stack(
                  children: [
                    _image != null
                        ? ClipOval(
                            child: Image.file(
                              _image!,
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                            ),
                          )
                        : CircleAvatar(
                            radius: 48,
                            backgroundColor: AppThemeColors.mutedBackground.resolve(
                              context,
                            ),
                            child: Text(
                              user.name.isNotEmpty ? user.name[0] : '',
                              style: TextStyle(
                                color: AppThemeColors.text.resolve(
                                  context,
                                ),
                                fontSize: 48,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                    const Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColor.emerald500,
                        child: Icon(
                          LucideIcons.camera,
                          color: AppColor.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              user.email,
              style: TextStyle(
                color: AppThemeColors.mutedText.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24),
            CustomTextFormField(
              controller: _name,
              labelText: 'Họ và tên',
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            CustomTextFormField(
              controller: _username,
              labelText: 'Tên người dùng',
              prefixIcon: LucideIcons.atSign,
              validator: (v) =>
                  (v == null || v.isEmpty) && user.username == null
                  ? null
                  : Validators.username(v),
            ),
            const SizedBox(height: 16),
            CustomDropdownField(
              labelText: 'Ngôn ngữ',
              hintText: 'Lựa chọn ngôn ngữ hiển thị',
              value: _selectedLanguage,
              items: Language.values.map((e) => e.code).toList(),
              itemLabel: (value) => Language.of(value).label,
              onChanged: (value) =>
                  setState(() => _selectedLanguage = value ?? 'vi'),
            ),
            const SizedBox(height: 16),
            CustomDropdownField(
              labelText: 'Múi giờ',
              hintText: 'Lựa chọn múi giờ',
              value: _selectedTimezone,
              items: _timezones,
              itemLabel: (value) => value,
              onChanged: (value) => setState(
                () => _selectedTimezone = value ?? 'Asia/Ho_Chi_Minh',
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              saving: vm.saving,
              onPressed: _save,
              label: 'Lưu thay đổi',
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              saving: vm.saving,
              onPressed: () async {
                if (await confirmDialog(
                      context: context,
                      icon: LucideIcons.trash2,
                      title: 'Xóa tài khoản',
                      message:
                          'Tài khoản và lịch sử trò chuyện AI sẽ bị xóa vĩnh viễn. Nếu bạn là trưởng nhóm, quyền sẽ được chuyển cho thành viên khác.',
                      confirmText: 'Xóa vĩnh viễn',
                    ) &&
                    context.mounted) {
                  await runAction(context, vm.deleteAccount);
                }
              },
              buttonColor: AppThemeColors.danger.resolve(context),
              label: 'Xóa tài khoản',
            ),
          ],
        ),
      ),
    );
  }
}
