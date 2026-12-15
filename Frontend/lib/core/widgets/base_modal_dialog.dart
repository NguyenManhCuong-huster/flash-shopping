import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/utils/app_theme_colors.dart';
import 'buttons/primary_button.dart';
import 'buttons/soft_button.dart';
import 'custom_text_form_field.dart';

/// Modal dialog dùng cho các trường hợp chỉ cần 1–2 ô nhập (tương tự BottomSheet mẫu).
///
/// Nếu không truyền [child], Dialog sẽ hiển thị mặc định 1 [CustomTextFormField]
/// được quản lý nội bộ và trả về chuỗi nhập vào qua [showDialog].
/// Nếu truyền [child] (ví dụ Column chứa 2 TextFormField), caller tự quản lý
/// trạng thái nhập và đóng dialog bằng Navigator.pop bên trong [child].
///
/// [onConfirm] được gọi khi nhấn nút Lưu. Nếu truyền [onConfirm], dialog sẽ không
/// tự động đóng — caller tự gọi Navigator.pop khi xử lý xong (hoặc giữ nguyên
/// dialog nếu muốn hiện lỗi). [result] là giá trị từ ô nhập mặc định (khi không
/// truyền [child]) hoặc null (khi truyền [child]).
class BaseModalDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? label;
  final String? hintText;
  final String? suffixText;
  final String? initial;
  final String? Function(String?)? validator;
  final String confirmText;
  final Widget? child;
  final FutureOr<void> Function(String? result)? onConfirm;

  const BaseModalDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.label,
    this.hintText,
    this.suffixText,
    this.initial,
    this.validator,
    this.confirmText = 'Lưu',
    this.child,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final textController = TextEditingController(text: initial);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppThemeColors.background.resolve(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (child != null) ...[
              child!,
            ] else ...[
              Form(
                key: formKey,
                child: CustomTextFormField(
                  labelText: label,
                  hintText: hintText,
                  suffixText: suffixText,
                  controller: textController,
                  validator: validator,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SoftButton(
                    onPressed: () => Navigator.pop(context),
                    label: 'Hủy',
                    borderRadius: 8,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    saving: false,
                    onPressed: () {
                      if (onConfirm != null) {
                        final result = child == null
                            ? (formKey.currentState!.validate()
                                  ? textController.text.trim()
                                  : null)
                            : null;
                        if (result != null || child != null) {
                          onConfirm!(result);
                        }
                      } else if (child != null) {
                        Navigator.pop(context);
                      } else if (formKey.currentState!.validate()) {
                        Navigator.pop(context, textController.text.trim());
                      }
                    },
                    label: confirmText,
                    borderRadius: 8,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Hiển thị BaseModalDialog dưới dạng showDialog.
///
/// Trả về ``Future<String?>`` khi không truyền [child] (chuỗi nhập từ ô text).
/// Nếu truyền [onConfirm], caller tự quản việc đóng dialog bên trong callback.
Future<T?> showBaseModalDialog<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  String? label,
  String? hintText,
  String? suffixText,
  String? initial,
  String? Function(String?)? validator,
  String confirmText = 'Lưu',
  FutureOr<void> Function(String? result)? onConfirm,
  Widget? child,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.8),
    builder: (context) => BaseModalDialog(
      title: title,
      subtitle: subtitle,
      label: label,
      hintText: hintText,
      suffixText: suffixText,
      initial: initial,
      validator: validator,
      confirmText: confirmText,
      onConfirm: onConfirm,
      child: child,
    ),
  );
}
