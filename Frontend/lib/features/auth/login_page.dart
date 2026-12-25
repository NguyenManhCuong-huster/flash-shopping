import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../user/user_service.dart';
import './session_service.dart';
import '../../core/utils/validators.dart';
import '../../core/api_client.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/custom_text_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/widgets_common.dart';
import 'auth_layout.dart';
import 'auth_view_model.dart';
import 'register_page.dart';
import 'verify_page.dart';
import 'reset_password_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        AuthViewModel(c.read<SessionService>(), c.read<UserService>()),
    child: const _LoginView(),
  );
}

class _LoginView extends StatefulWidget {
  const _LoginView();
  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    final expired = context.read<SessionService>().expiredMessage;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (expired != null && mounted)
        showToastMessage(context, expired, error: true);
      _checkConnection();
    });
  }

  /// Kiểm tra máy chủ trước khi cho đăng nhập (hiển thị trạng thái dưới dòng "Máy chủ").
  Future<bool> _checkConnection() async {
    if (!mounted) return false;
    setState(() => _checking = true);
    final ok = await context.read<SessionService>().checkConnection();
    if (mounted) setState(() => _checking = false);
    return ok;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!await _checkConnection()) {
      if (mounted)
        showToastMessage(
          context,
          'Không kết nối được máy chủ. Kiểm tra mạng hoặc địa chỉ máy chủ.',
          error: true,
        );
      return;
    }
    if (!mounted) return;
    final vm = context.read<AuthViewModel>();
    try {
      final r = await vm.login(_username.text, _password.text);
      if (r is LoginNeedsVerify && mounted) {
        showToastMessage(
          context,
          'Email chưa được xác minh. Mã mới đã được gửi tới ${r.email}.',
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: vm,
              child: VerifyPage(email: r.email, confirmToken: r.confirmToken),
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) showToastMessage(context, e.message, error: true);
    }
  }

  Future<void> _editServer() async {
    final vm = context.read<AuthViewModel>();
    final url = await showBaseModalDialog(
      context: context,
      title: 'Địa chỉ máy chủ API',
      subtitle: 'Nhập địa chỉ máy chủ API mới',
      label: 'Ví dụ http://192.168.1.10:3001',
      initial: vm.serverUrl,
      validator: (v) => (v == null || !v.startsWith('http'))
          ? 'Địa chỉ phải bắt đầu bằng http:// hoặc https://'
          : null,
    );
    if (url != null) {
      await vm.setServerUrl(url);
      setState(() {});
      await _checkConnection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return AuthScaffoldLayout(
      title: 'Đăng nhập',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextFormField(
              controller: _username,
              labelText: 'Tên đăng nhập',
              prefixIcon: LucideIcons.user,
              keyboardType: TextInputType.text,
              validator: Validators.username,
            ),
            const SizedBox(height: 16),
            CustomTextFormField(
              controller: _password,
              labelText: 'Mật khẩu',
              prefixIcon: LucideIcons.lock,
              hintText: 'Tối thiểu 8 ký tự',
              obscureText: _obscure,
              suffixIcon: _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
              suffixIconOnTap: () => setState(() => _obscure = !_obscure),
              validator: Validators.password,
              onFieldSubmitted: () => _submit(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomTextButton(
                  onPressed: () {
                    setState(() {
                      _rememberMe = !_rememberMe;
                    });
                  },
                  label: 'Ghi nhớ đăng nhập',
                  icon: _rememberMe
                      ? LucideIcons.squareCheck
                      : LucideIcons.square,
                  iconColor: _rememberMe
                      ? AppThemeColors.primary.resolve(context)
                      : AppThemeColors.mutedText.resolve(context),
                ),
                CustomTextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ResetPasswordPage(),
                    ),
                  ),
                  label: 'Quên mật khẩu?',
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              saving: vm.saving,
              onPressed: _submit,
              label: 'Đăng nhập',
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Chưa có tài khoản?',
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: 8),
                CustomTextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: vm,
                        child: const RegisterPage(),
                      ),
                    ),
                  ),
                  label: 'Đăng ký ngay',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildServerStatus(
              vm,
              context.watch<SessionService>().connectionError,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerStatus(AuthViewModel vm, String? error) {
  // 1. Chọn icon theo trạng thái
  final Widget statusIcon;
  if (_checking) {
    statusIcon = SizedBox(
      width: 14,
      height: 14,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: AppThemeColors.mutedText.resolve(context),
      ),
    );
  } else if (error == null) {
    statusIcon = Icon(
      LucideIcons.circleCheck,
      size: 16,
      color: AppThemeColors.success.resolve(context),
    );
  } else {
    statusIcon = Icon(
      LucideIcons.circleAlert,
      size: 16,
      color: AppThemeColors.error.resolve(context),
    );
  }

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Hàng gộp: [Icon trạng thái] + [Nút Máy chủ: URL]
      Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          statusIcon,
          const SizedBox(width: 6),
          Flexible(
            child: CustomTextButton(
              onPressed: _editServer,
              label: 'Máy chủ: ${vm.serverUrl}',
            ),
          ),
        ],
      ),

      // Chỉ hiện thông báo lỗi và nút Thử lại khi thực sự có lỗi
      if (error != null && !_checking) ...[
        const SizedBox(height: 4),
        Text(
          error,
          style: TextStyle(
            color: AppThemeColors.mutedText.resolve(context),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        CustomTextButton(
          onPressed: _checkConnection,
          label: 'Thử lại',
        ),
      ],
    ],
  );
}
}
