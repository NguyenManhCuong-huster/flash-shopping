import 'package:flutter/material.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/soft_button.dart';

class ConfirmDialog extends StatefulWidget {
  final IconData icon;
  final String title;
  final String content;
  final String cancelText;
  final String confirmText;
  final VoidCallback? onCancel;
  final VoidCallback onConfirm;
  const ConfirmDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.content,
    required this.cancelText,
    required this.confirmText,
    this.onCancel,
    required this.onConfirm,
  });

  @override
  State<ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<ConfirmDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: AppColor.transparent,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppThemeColors.background.resolve(context),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppThemeColors.redCard.resolve(context),
              ),
              child: Icon(widget.icon, size: 48, color: AppColor.red500),
            ),
            const SizedBox(height: 16),
            Text(
              widget.title,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.content,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppThemeColors.mutedText.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SoftButton(
                    onPressed: () {
                      if (widget.onCancel != null) {
                        widget.onCancel!();
                      }
                      Navigator.pop(context);
                    },
                    label: widget.cancelText,
                    labelColor: AppThemeColors.danger.resolve(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    saving: false,
                    onPressed: () {
                      widget.onConfirm();
                      Navigator.pop(context, true);
                    },
                    label: widget.confirmText,
                    buttonColor: AppThemeColors.danger.resolve(context),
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

Future<bool> confirmDialog({
  required BuildContext context,
  required IconData icon,
  required String title,
  required String message,
  String cancelText = 'Hủy',
  String confirmText = 'Xóa',
  bool danger = true,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.8),
    builder: (context) => ConfirmDialog(
      icon: icon,
      title: title,
      content: message,
      cancelText: cancelText,
      confirmText: confirmText,
      onCancel: () {
        Navigator.pop(context, false);
      },
      onConfirm: () {
        Navigator.pop(context, true);
      },
    ),
  );
  return ok ?? false;
}
