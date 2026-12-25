import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/widgets_common.dart';
import '../food/food.dart';
import 'fridge_item.dart';

class AddPurchasedItemToFridgeModal extends StatefulWidget {
  final int shoppingItemId;
  final Food food;
  final double quantity;
  final DateTime? purchasedAt;
  final String? note;

  const AddPurchasedItemToFridgeModal({
    super.key,
    required this.shoppingItemId,
    required this.food,
    required this.quantity,
    this.purchasedAt,
    this.note,
  });

  @override
  State<AddPurchasedItemToFridgeModal> createState() =>
      _AddPurchasedItemToFridgeModalState();
}

class _AddPurchasedItemToFridgeModalState
    extends State<AddPurchasedItemToFridgeModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _dateController;
  final TextEditingController _noteController = TextEditingController();
  DateTime _useWithin = DateTime.now();
  StorageLocation _selectedLocation = StorageLocation.cool;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _useWithin = today;
    _dateController = TextEditingController(
      text: '${_useWithin.day}/${_useWithin.month}/${_useWithin.year}',
    );
    _noteController.text = widget.note ?? '';
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _useWithin.isBefore(today) ? today : _useWithin,
      firstDate: today,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppThemeColors.primary.resolve(context),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _useWithin = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
        );
        _dateController.text =
            '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
      });
    }
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_useWithin.isBefore(today.subtract(const Duration(days: 1)))) {
      showToastMessage(
        context,
        'Ngày hết hạn không được trước ngày hiện tại',
        error: true,
      );
      return;
    }
    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      AddPurchasedItemSubmitData(
        useWithin: _useWithin,
        location: _selectedLocation,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Text(
                'Vị trí lưu trữ',
                style: TextStyle(
                  color: AppThemeColors.mutedText.resolve(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                LucideIcons.asterisk,
                size: 12,
                color: AppThemeColors.danger.resolve(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildLocationCard(StorageLocation.cool)),
              const SizedBox(width: 16),
              Expanded(child: _buildLocationCard(StorageLocation.freezer)),
              const SizedBox(width: 16),
              Expanded(child: _buildLocationCard(StorageLocation.other)),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Hạn sử dụng (Tùy chọn)',
            hintText: 'DD/MM/YYYY',
            controller: _dateController,
            readOnly: true,
            prefixIcon: LucideIcons.calendar,
            onTap: _selectDate,
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Ghi chú (Tùy chọn)',
            hintText: 'Nhập ghi chú',
            controller: _noteController,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            onPressed: _submit,
            label: 'Thêm vào tủ lạnh',
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(StorageLocation location) {
    final isSelected = _selectedLocation == location;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedLocation = location);
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.emeraldCard.resolve(context)
              : AppThemeColors.surface.resolve(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppThemeColors.emeraldBorder.resolve(context)
                : AppThemeColors.slateBorder.resolve(context),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              location.icon,
              size: 24,
              color: isSelected
                  ? AppThemeColors.emeraldBorder.resolve(context)
                  : AppThemeColors.slateBorder.resolve(context),
            ),
            const SizedBox(height: 4),
            Text(
              location.label,
              style: TextStyle(
                color: isSelected
                    ? AppColor.emerald500
                    : AppThemeColors.mutedText.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
