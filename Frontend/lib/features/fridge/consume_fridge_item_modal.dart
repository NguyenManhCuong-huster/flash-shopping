import 'package:flutter/material.dart';
import '../food/food.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';

/// Form ghi nhận dùng/bỏ thực phẩm: chỉ thu thập dữ liệu và trả về [ConsumeFridgeItemSubmitData].
class ConsumeFridgeItemModal extends StatefulWidget {
  const ConsumeFridgeItemModal({
    super.key,
    required this.item,
    required this.discard,
  });
  final FridgeItem item;
  final bool discard;

  @override
  State<ConsumeFridgeItemModal> createState() => _ConsumeFridgeItemModalState();
}

class _ConsumeFridgeItemModalState extends State<ConsumeFridgeItemModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _quantityController = TextEditingController(
    text: FormatUtils.formatQuantity(widget.item.quantity).replaceAll(',', '.'),
  );
  final TextEditingController _noteController = TextEditingController();

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      ConsumeFridgeItemSubmitData(
        quantity: double.parse(_quantityController.text.replaceAll(',', '.')),
        discard: widget.discard,
        note: note.isEmpty ? null : note,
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
        children: [
          CustomTextFormField(
            controller: _quantityController,
            labelText: widget.discard ? 'Số lượng vứt bỏ' : 'Số lượng đã dùng',
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Hãy nhập số lượng';
              }
              final quantity = double.tryParse(value.replaceAll(',', '.'));
              if (quantity == null || quantity <= 0) {
                return 'Số lượng không hợp lệ';
              }
              if (quantity > widget.item.quantity) {
                return 'Số lượng vượt quá số lượng hiện có';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            controller: _noteController,
            labelText: 'Ghi chú (tùy chọn)',
            maxLines: 3,
            maxLength: 200,
          ),
          const SizedBox(height: 16),
          PrimaryButton(saving: false, onPressed: _submit, label: 'Xác nhận'),
        ],
      ),
    );
  }
}
