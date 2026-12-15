import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'shopping.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/custom_text_form_field.dart';

/// Form sửa mặt hàng chưa mua: chỉ thu thập dữ liệu và trả về [UpdateShoppingItemSubmitData].
class UpdatePendingItemModal extends StatefulWidget {
  const UpdatePendingItemModal({super.key, required this.shoppingItem});
  final ShoppingItem shoppingItem;

  @override
  State<UpdatePendingItemModal> createState() => _UpdatePendingItemModalState();
}

class _UpdatePendingItemModalState extends State<UpdatePendingItemModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _quantityController = TextEditingController(
    text: widget.shoppingItem.quantity.toString(),
  );
  late final TextEditingController _noteController = TextEditingController(
    text: widget.shoppingItem.note ?? '',
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      UpdateShoppingItemSubmitData(
        quantity: double.tryParse(_quantityController.text),
        note: note.isNotEmpty ? note : null,
      ),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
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
                    widget.shoppingItem.food.name,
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
                    'Định lượng ban đầu',
                    style: TextStyle(
                      color: AppThemeColors.muted.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.shoppingItem.quantity} ${widget.shoppingItem.food.unit.name}',
                    style: const TextStyle(
                      color: AppColor.secondary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Divider(height: 33, color: AppThemeColors.divider.resolve(context)),
          CustomTextFormField(
            labelText: 'Định lượng mới (Tùy chọn)',
            hintText: 'Nhập định lượng mới',
            controller: _quantityController,
            suffixText: widget.shoppingItem.food.unit.name,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Ghi chú (tùy chọn)',
            hintText: 'Nhập ghi chú cho mặt hàng (nếu cần)',
            controller: _noteController,
            maxLines: 3,
            maxLength: 1000,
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
}
