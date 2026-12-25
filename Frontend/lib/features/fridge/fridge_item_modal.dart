import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import 'fridge_item.dart';

/// Form sửa thực phẩm trong tủ lạnh (hạn dùng, vị trí, ghi chú): chỉ thu thập dữ liệu
/// và trả về [FridgeItemSubmitData]; trả về null nếu không có gì thay đổi.
class FridgeItemModal extends StatefulWidget {
  const FridgeItemModal({super.key, required this.item});
  final FridgeItem? item;

  @override
  State<FridgeItemModal> createState() => _FridgeItemModalState();
}

class _FridgeItemModalState extends State<FridgeItemModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _dateController = TextEditingController(
    text: FormatUtils.formatDate(widget.item?.useWithin ?? DateTime.now()),
  );
  late final TextEditingController _noteController = TextEditingController(
    text: widget.item?.note ?? '',
  );
  late DateTime _useWithin = widget.item?.useWithin ?? DateTime.now();
  late StorageLocation _selectedLocation = widget.item?.location ?? StorageLocation.unknown;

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
    final item = widget.item;
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();
    final useWithinChanged = isoDate(_useWithin) != isoDate(item?.useWithin ?? DateTime.now());
    if (!useWithinChanged &&
        _selectedLocation == item?.location &&
        note == item?.note) {
      Navigator.pop(context);
      return;
    }
    Navigator.pop(
      context,
      FridgeItemSubmitData(
        useWithin: useWithinChanged ? _useWithin : null,
        location: _selectedLocation,
        note: note,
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
                color: AppThemeColors.mutedText.resolve(context),
                fontSize: 16,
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
        padding: const EdgeInsets.all(8),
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
              size: 24,
              color: isSelected ? AppThemeColors.emeraldBorder.resolve(context) : AppThemeColors.slateBorder.resolve(context),
            ),
            const SizedBox(height: 4),
            Text(
              location.label,
              style: TextStyle(
                color: isSelected ? AppColor.emerald500 : AppThemeColors.mutedText.resolve(context),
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
