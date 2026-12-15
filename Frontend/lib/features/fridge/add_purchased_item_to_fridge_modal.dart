import '../../core/utils/format.dart';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../food/food.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/custom_dropdown_field.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';

class AddPurchasedItemToFridgeModal extends StatefulWidget {
  final int shoppingItemId;
  final Food food;
  final double quantity;
  final DateTime? purchasedAt;

  const AddPurchasedItemToFridgeModal({
    super.key,
    required this.shoppingItemId,
    required this.food,
    required this.quantity,
    this.purchasedAt,
  });

  @override
  State<AddPurchasedItemToFridgeModal> createState() =>
      _AddPurchasedItemToFridgeModalState();
}

class _AddPurchasedItemToFridgeModalState
    extends State<AddPurchasedItemToFridgeModal> {
  final _form = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _useWithin;
  StorageLocation _selectedLocation = StorageLocation.cool;

  @override
  void initState() {
    super.initState();
    _useWithin = null;
  }

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppThemeColors.primary.resolve(context)),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _useWithin = pickedDate;
        _dateController.text =
            '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
      });
    }
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (_useWithin == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Hãy chọn ngày hết hạn')));
      return;
    }
    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      AddPurchasedItemSubmitData(
        useWithin: _useWithin!,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thực phẩm',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.food.name,
                      style: TextStyle(
                        color: AppThemeColors.primary.resolve(context),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Định lượng thực tế',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.quantity} ${widget.food.unit.name}',
                      style: TextStyle(
                        color: AppColor.secondary,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
            _buildLocationSeclector(),
            const SizedBox(height: 16),
            CustomTextFormField(
              labelText: 'Hạn sử dụng (Tùy chọn)',
              hintText: 'DD/MM/YYYY',
              controller: _dateController,
              readOnly: true,
              onTap: _selectDate,
              suffixIcon: LucideIcons.calendar,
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
              label: 'Lưu thông tin',
            ),
            const SizedBox(height: 6),
            OutlineButton(
              onPressed: () => Navigator.pop(context),
              backgroundColor: AppColor.red50,
              label: 'Xóa khỏi danh sách',
              labelColor: AppColor.red500,
            ),
          ],
        ),
    );
  }

  Widget _buildLocationSeclector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Vị trí lưu trữ',
              style: TextStyle(
                color: AppThemeColors.muted.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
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
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _buildLocationCard(StorageLocation.cool)),
            const SizedBox(width: 16),
            Expanded(child: _buildLocationCard(StorageLocation.freezer)),
            const SizedBox(width: 16),
            Expanded(child: _buildLocationCard(StorageLocation.other)),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationCard(StorageLocation location) {
    final isSelected = _selectedLocation == location;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedLocation = location);
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected ? AppThemeColors.emeraldCard.resolve(context) : AppThemeColors.slateCard.resolve(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppThemeColors.emeraldBorder.resolve(context) : AppThemeColors.slateBorder.resolve(context),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              location.icon,
              size: 20,
              color: isSelected ? AppThemeColors.emeraldBorder.resolve(context) : AppThemeColors.slateBorder.resolve(context),
            ),
            const SizedBox(height: 4),
            Text(
              location.label,
              style: TextStyle(
                color: isSelected ? AppColor.emerald500 : AppThemeColors.muted.resolve(context),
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
