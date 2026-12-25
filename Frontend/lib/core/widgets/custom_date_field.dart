import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../utils/format.dart';
import '../utils/app_theme_colors.dart';

/// Ô chọn ngày hiển thị dd/MM/yyyy.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final d = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: firstDate ?? DateTime(now.year - 1),
          lastDate: lastDate ?? DateTime(now.year + 5),
        );
        if (d != null) onChanged(d);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          isDense: true,
          labelText: label,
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
          suffixIcon: Icon(
            LucideIcons.calendar,
            size: 16,
            color: AppThemeColors.mutedText.resolve(context),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppThemeColors.slateBorder.resolve(context),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppThemeColors.primary.resolve(context),
            ),
          ),
          filled: true,
          fillColor: AppThemeColors.surface.resolve(context),
        ),
        child: Text(
          value == null ? 'Chọn ngày' : FormatUtils.formatDate(value!),
        ),
      ),
    );
  }
}
