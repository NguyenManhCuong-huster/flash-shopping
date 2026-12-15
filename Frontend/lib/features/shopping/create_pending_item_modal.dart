import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/widgets_common.dart';
import '../food/food.dart';
import '../food/food_picker_modal.dart';
import '../food/food_service.dart';
import '../food/food_view_model.dart';
import 'shopping.dart';

/// Form thêm mặt hàng vào phiên mua sắm: chỉ thu thập dữ liệu và trả về [ShoppingItemSubmitData].
class CreatePendingItemModal extends StatefulWidget {
  const CreatePendingItemModal({super.key});

  @override
  State<CreatePendingItemModal> createState() => _CreatePendingItemModalState();
}

class _CreatePendingItemModalState extends State<CreatePendingItemModal> {
  final _form = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  Food? _selectedFood;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedFood == null) {
      showToastMessage(context, 'Vui lòng chọn thực phẩm cần mua', error: true);
      return;
    }
    if (_form.currentState?.validate() != true) return;

    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      ShoppingItemSubmitData(
        foodId: _selectedFood!.id,
        foodName: _selectedFood!.name,
        categoryId: _selectedFood!.category.id,
        unitId: _selectedFood!.unit.id,
        quantity: double.tryParse(_quantityController.text.trim()) ?? 1,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFoodSelector(),
            const SizedBox(height: 16),
            CustomTextFormField(
              labelText: 'Định lượng cần mua',
              required: true,
              hintText: 'Nhập số lượng',
              suffixText: _selectedFood?.unit.name ?? '--',
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              validator: (v) =>
                  Validators.required(v, 'Định lượng cần mua') ??
                  Validators.quantity(v),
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
              label: 'Thêm vào danh sách',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Thực phẩm',
              style: TextStyle(
                color: AppThemeColors.muted.resolve(context),
                fontSize: 12,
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
        const SizedBox(height: 8),
        if (_selectedFood == null)
          OutlineButton(
            onPressed: () async {
              final food = await showBaseModalBottomSheet<Food>(
                context: context,
                title: 'Chọn thực phẩm',
                icon: LucideIcons.packagePlus,
                subtitle: 'Tìm hoặc tạo mới thực phẩm cần mua',
                isScrollable: false,
                child: ChangeNotifierProvider(
                  create: (context) =>
                      FoodsViewModel(context.read<FoodService>())..initPicker(),
                  child: const FoodPickerModal(),
                ),
              );
              if (food != null && mounted) {
                setState(() => _selectedFood = food);
              }
            },
            backgroundColor: AppThemeColors.amberCard.resolve(context),
            borderColor: AppThemeColors.amberBorder.resolve(context),
            borderRadius: 8,
            label: 'Chọn thực phẩm',
            labelColor: AppThemeColors.secondary.resolve(context),
          )
        else
          GestureDetector(
            onTap: () async {
              final food = await showBaseModalBottomSheet<Food>(
                context: context,
                title: 'Chọn thực phẩm',
                icon: LucideIcons.packagePlus,
                subtitle: 'Tìm hoặc tạo mới thực phẩm cần mua',
                isScrollable: false,
                child: ChangeNotifierProvider(
                  create: (context) =>
                      FoodsViewModel(context.read<FoodService>())..initPicker(),
                  child: const FoodPickerModal(),
                ),
              );
              if (food != null && mounted) {
                setState(() => _selectedFood = food);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppThemeColors.slateCard.resolve(context),
                border: Border.all(
                  color: AppThemeColors.slateBorder.resolve(context),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: CategoryType.getCategoryTypeFromId(
                        _selectedFood!.category.id,
                      ).badgeColor.resolve(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      CategoryType.getCategoryTypeFromId(
                        _selectedFood!.category.id,
                      ).icon,
                      size: 20,
                      color: CategoryType.getCategoryTypeFromId(
                        _selectedFood!.category.id,
                      ).color.resolve(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedFood!.name,
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Đơn vị: ${_selectedFood!.unit.name}',
                          style: TextStyle(
                            color: AppThemeColors.muted.resolve(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: AppThemeColors.muted.resolve(context),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
