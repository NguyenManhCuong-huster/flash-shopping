import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/notifications/media_resolver.dart';
import '../api_client.dart';
import '../../core/utils/app_theme_colors.dart';
import 'app_toast.dart';
import 'buttons/custom_text_button.dart';
import 'base_modal_dialog.dart';

/// Thông báo toast sau mỗi hành động. Hiển thị ở vị trí trên cùng, tự biến mất sau 3 giây.
/// Giữ nguyên tên hàm showMessage để các trang đang gọi không bị lỗi,
/// nhưng nội dung hiện đại đã chuyển sang widget toast.
void showToastMessage(
  BuildContext context,
  String text, {
  bool error = false,
  VoidCallback? retry,
}) {
  showToast(
    context,
    message: text,
    error: error,
    position: ToastPosition.top,
    duration: const Duration(seconds: 3),
  );
}

/// Chạy thao tác ghi, hiện thông báo thành công/thất bại. Trả về kết quả (null nếu lỗi).
Future<T?> runAction<T>(
  BuildContext context,
  Future<T> Function() action, {
  String? success,
  bool retryable = true,
}) async {
  try {
    final r = await action();
    if (success != null && context.mounted) showToastMessage(context, success);
    return r;
  } on ApiException catch (e) {
    if (context.mounted) {
      showToastMessage(
        context,
        e.message,
        error: true,
        retry: e.network && retryable
            ? () => runAction(context, action, success: success)
            : null,
      );
    }
    return null;
  }
}

/// Hộp thoại nhập một dòng văn bản.
///
/// Nếu truyền [onConfirm], dialog sẽ không tự động đóng — caller tự gọi
/// Navigator.pop khi xử lý xong.
Future<String?> showInputDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
  String? label,
  String? initial,
  String? Function(String?)? validator,
  String confirmText = 'Lưu',
  FutureOr<void> Function(String? result)? onConfirm,
}) {
  return showBaseModalDialog<String>(
    context: context,
    title: title,
    subtitle: subtitle,
    label: label,
    initial: initial,
    validator: validator,
    confirmText: confirmText,
    onConfirm: onConfirm,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.onPress, this.subtitle});
  final String title;
  final VoidCallback? onPress;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppThemeColors.title.resolve(context),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (onPress != null)
          CustomTextButton(onPressed: onPress, label: subtitle ?? 'Xem tất cả'),
        if (onPress == null && subtitle != null)
          Text(
            subtitle!,
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
  }
}

/// Ảnh từ server (đường dẫn tương đối /uploads/...) hoặc biểu tượng mặc định.
class NetImage extends StatelessWidget {
  const NetImage(
    this.path, {
    super.key,
    this.size = 44,
    this.icon = Icons.local_grocery_store_outlined,
    this.circle = false,
  });
  final String? path;
  final double size;
  final IconData icon;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final url = context.read<MediaResolver>().url(path);
    final placeholder = Container(
      width: size,
      height: size,
      color: AppThemeColors.primary.resolve(context).withValues(alpha: 0.08),
      child: Icon(
        icon,
        color: AppThemeColors.primary.resolve(context),
        size: size * 0.55,
      ),
    );
    final img = url == null
        ? placeholder
        : Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => placeholder,
          );
    return circle
        ? ClipOval(child: img)
        : ClipRRect(borderRadius: BorderRadius.circular(16), child: img);
  }
}

/// Số căn phải (NFR01).
class NumText extends StatelessWidget {
  const NumText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.right,
    style: style ?? const TextStyle(fontWeight: FontWeight.w600),
  );
}

Future<T?> pushPage<T>(BuildContext context, Widget page) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));
