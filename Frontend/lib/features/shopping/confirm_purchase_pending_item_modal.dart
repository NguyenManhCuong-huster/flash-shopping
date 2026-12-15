import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'shopping.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/custom_text_form_field.dart';

class ConfirmPurchasePendingItemModal extends StatefulWidget {
  const ConfirmPurchasePendingItemModal({
    super.key,
    required this.shoppingItem,
  });
  final ShoppingItem shoppingItem;

  @override
  State<ConfirmPurchasePendingItemModal> createState() =>
      _ConfirmPurchasePendingItemModalState();
}

class _ConfirmPurchasePendingItemModalState
    extends State<ConfirmPurchasePendingItemModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _quantityController = TextEditingController(
    text: widget.shoppingItem.quantity.toString(),
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      ConfirmPurchasePendingItemSubmitData(
        quantity: double.parse(_quantityController.text),
      ),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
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
                    'Định lượng cần mua',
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
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
          CustomTextFormField(
            labelText: 'Định lượng thực tế',
            hintText: 'Nhập định lượng thực tế',
            suffixText: widget.shoppingItem.food.unit.name,
            controller: _quantityController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(saving: false, onPressed: _submit, label: 'Xác nhận'),
        ],
      ),
    );
  }
}
