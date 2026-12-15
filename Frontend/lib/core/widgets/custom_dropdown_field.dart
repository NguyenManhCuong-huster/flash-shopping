import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

class CustomDropdownField<T> extends StatelessWidget {
  final String? labelText;
  final IconData? labelIcon;
  final bool? required;
  final String? hintText;
  final IconData? prefixIcon;

  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;

  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;

  const CustomDropdownField({
    super.key,
    this.labelText,
    required this.items,
    required this.itemLabel,
    this.labelIcon,
    this.hintText,
    this.prefixIcon,
    this.value,
    this.required,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final selectedValue = items.any((item) => item == value) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && labelText!.isNotEmpty) ...[
          Row(
            children: [
              if (labelIcon != null) ...[
                Icon(labelIcon, size: 16, color: AppThemeColors.muted.resolve(context)),
                const SizedBox(width: 8),
              ],
              Text(
                labelText!,
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              if (required == true) ...[
                const SizedBox(width: 8),
                const Text(
                  '*',
                  style: TextStyle(
                    color: AppColor.red500,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
        ],

        // Dropdown
        DropdownButtonFormField<T>(
          initialValue: selectedValue,
          isExpanded: true,
          icon: Icon(
            LucideIcons.chevronDown,
            size: 16,
            color: AppThemeColors.muted.resolve(context),
          ),
          hint: Text(
            hintText ?? 'Chọn $labelText',
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          decoration: InputDecoration(
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 16, color: AppThemeColors.muted.resolve(context))
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppThemeColors.slateBorder.resolve(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppThemeColors.primary.resolve(context)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColor.red500),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColor.red500),
            ),
            filled: true,
            fillColor: AppThemeColors.surface.resolve(context),
          ),

          style: TextStyle(
            color: AppThemeColors.text.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),

          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
            );
          }).toList(),

          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }
}
