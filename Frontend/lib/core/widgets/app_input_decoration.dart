import 'package:flutter/material.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

class AppInputDecoration {
  static const double height = 48;
  static const double iconSize = 16;
  static const double borderRadius = 8;

  static InputDecoration build(
    BuildContext context, {
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    IconData? suffixIcon,
    VoidCallback? suffixIconOnTap,
    String? prefixText,
    String? suffixText,
    bool? hasError,
    bool hasValidator = false,
    String? counterText,
    int? maxLines = 1,
    int? maxLength,
  }) {
    final bool isSingleLine = maxLines == null || maxLines == 1;
    // Có hiển thị phần phụ bên dưới khung viền (báo lỗi hoặc bộ đếm ký tự) hay không
    final bool hasBottomHelper =
        hasValidator || (maxLength != null && counterText != '');

    final borderColor = hasError == true
        ? AppColor.red500
        : AppThemeColors.slateBorder.resolve(context);
    OutlineInputBorder buildBorder(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: color, width: 1),
      );
    }

    return InputDecoration(
      constraints: (isSingleLine && !hasBottomHelper)
          ? const BoxConstraints(minHeight: height, maxHeight: height)
          : const BoxConstraints(minHeight: height),
      isDense: false,
      alignLabelWithHint: !isSingleLine,
      contentPadding: const EdgeInsets.all(12),

      labelText: labelText,
      labelStyle: TextStyle(
        color: AppThemeColors.mutedText.resolve(context),
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
      floatingLabelStyle: TextStyle(
        color: AppThemeColors.primary.resolve(context),
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),

      hintText: hintText,
      hintStyle: TextStyle(
        color: AppThemeColors.mutedText.resolve(context),
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),

      counterText: counterText,
      counterStyle: TextStyle(
        color: AppThemeColors.mutedText.resolve(context),
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),

      prefixIcon: prefixIcon != null
          ? SizedBox(
              width: height,
              height: height,
              child: Center(
                child: Icon(
                  prefixIcon,
                  size: iconSize,
                  color: AppThemeColors.mutedText.resolve(context),
                ),
              ),
            )
          : null,

      prefixIconConstraints: const BoxConstraints.tightFor(
        width: height,
        height: height,
      ),

      prefixText: prefixText,

      suffixIcon: suffixIcon != null
          ? InkWell(
              onTap: suffixIconOnTap,
              child: Icon(
                suffixIcon,
                size: iconSize,
                color: AppThemeColors.mutedText.resolve(context),
              ),
            )
          : null,

      suffixIconConstraints: const BoxConstraints.tightFor(
        width: height,
        height: height,
      ),

      suffixText: suffixText,

      enabledBorder: buildBorder(borderColor),

      focusedBorder: buildBorder(
        hasError == true
            ? AppThemeColors.danger.resolve(context)
            : AppThemeColors.primary.resolve(context),
      ),
      errorBorder: buildBorder(AppThemeColors.danger.resolve(context)),
      focusedErrorBorder: buildBorder(AppThemeColors.danger.resolve(context)),
      filled: true,
      fillColor: AppThemeColors.surface.resolve(context),
    );
  }
}
