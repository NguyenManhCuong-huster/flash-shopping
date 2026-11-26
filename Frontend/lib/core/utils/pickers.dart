import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:provider/provider.dart';

import '../../features/food/food_service.dart';
import '../../features/food/food.dart';
import '../api_client.dart';
import '../model_common.dart';
import 'app_colors.dart';
import 'format.dart';
import '../widgets/widgets_common.dart';
import '../widgets/custom_text_form_field.dart';
import '../widgets/buttons/primary_button.dart';

/// Ô chọn ngày hiển thị dd/MM/yyyy.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onChanged, this.firstDate, this.lastDate});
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
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today, size: 18)),
        child: Text(value == null ? 'Chọn ngày' : FormatUtils.formatDate(value!)),
      ),
    );
  }
}
