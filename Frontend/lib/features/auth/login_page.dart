import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../user/user_service.dart';
import './session_service.dart';
import '../../core/utils/validators.dart';
import '../../core/api_client.dart';
import '../../core/utils/app_theme_colors.dart';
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
<<<<<<< HEAD
  bool _rememberMe = false;
=======
  bool _checking = false;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

  @override
  void initState() {
    super.initState();
    final expired = context.read<SessionService>().expiredMessage;
<<<<<<< HEAD
    if (expired != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => showToastMessage(context, expired, error: true),
      );
    }
=======
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (expired != null && mounted) showMessage(context, expired, error: true);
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
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!await _checkConnection()) {
      if (mounted) showMessage(context, 'Không kết nối được máy chủ. Kiểm tra mạng hoặc địa chỉ máy chủ.', error: true);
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
    final url = await showInputDialog(
      context,
      title: 'Địa chỉ máy chủ API',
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
                      : AppThemeColors.muted.resolve(context),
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
                    color: AppThemeColors.muted.resolve(context),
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
            CustomTextButton(
              onPressed: _editServer,
              label: 'Máy chủ: ${vm.serverUrl}',
            ),
            _buildConnectionStatus(context.watch<SessionService>().connectionError),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatus(String? error) {
    final Color color;
    final IconData icon;
    final String text;
    if (_checking) {
      (color, icon, text) = (AppColor.gray500, LucideIcons.loaderCircle, 'Đang kiểm tra kết nối...');
    } else if (error == null) {
      (color, icon, text) = (AppColor.success, LucideIcons.circleCheck, 'Đã kết nối máy chủ');
    } else {
      (color, icon, text) = (AppColor.danger, LucideIcons.wifiOff, error);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: TextStyle(color: color, fontSize: 13), textAlign: TextAlign.center)),
          if (error != null && !_checking)
            TextButton(onPressed: _checkConnection, child: const Text('Thử lại')),
        ],
      ),
    );
  }
}
