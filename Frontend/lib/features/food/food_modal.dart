import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import 'food.dart';
import 'food_view_model.dart';

class FoodModal extends StatefulWidget {
  const FoodModal({super.key, this.food});
  final Food? food;

  @override
  State<FoodModal> createState() => _FoodModalState();
}

class _FoodModalState extends State<FoodModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _foodNameController;
  NamedItem? _selectedCategory;
  NamedItem? _selectedUnit;

  @override
  void initState() {
    super.initState();
    _foodNameController = TextEditingController(text: widget.food?.name ?? '');
    _selectedCategory = widget.food?.category;
    _selectedUnit = widget.food?.unit;
  }

  void _submit() {
    if (_form.currentState?.validate() != true) return;
    final submitData = FoodSubmitData(
      name: _foodNameController.text.trim(),
      category: _selectedCategory!,
      unit: _selectedUnit!,
    );
    Navigator.pop(context, submitData);
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FoodsViewModel>();
    final categories = vm.categories;
    final units = vm.units;
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextFormField(
            labelText: 'Tên thực phẩm',
            required: true,
            hintText: 'Nhập tên thực phẩm',
            controller: _foodNameController,
            validator: (v) =>
                Validators.required(v, 'Tên thực phẩm') ??
                Validators.maxLength(v, 150, 'Tên thực phẩm'),
          ),
          const SizedBox(height: 16),
          _buildCategoryPicker(vm, categories, _selectedCategory),
          const SizedBox(height: 16),
          _buildUnitPicker(vm, units, _selectedUnit),
          const SizedBox(height: 16),
          PrimaryButton(saving: vm.saving, onPressed: _submit),
        ],
      ),
    );
  }

  Widget _buildCategoryPicker(
    FoodsViewModel vm,
    List<NamedItem> categories,
    NamedItem? selectedCategory,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Danh mục',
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: categories.map((category) {
            final selected = selectedCategory?.id == category.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = category),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: selected ? AppThemeColors.emeraldCard.resolve(context) : AppThemeColors.slateCard.resolve(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppThemeColors.emeraldBorder.resolve(context) : AppThemeColors.slateBorder.resolve(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CategoryType.getCategoryTypeFromId(category.id).icon,
                      size: 16,
                      color: CategoryType.getCategoryTypeFromId(
                        category.id,
                      ).color.resolve(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category.name,
                      style: TextStyle(
                        color: selected ? AppThemeColors.primary.resolve(context) : AppThemeColors.muted.resolve(context),
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildUnitPicker(
    FoodsViewModel vm,
    List<NamedItem> units,
    NamedItem? selectedUnit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(
            'Đơn vị',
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
        ],),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: units.map((unit) {
            final selected = selectedUnit?.id == unit.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedUnit = unit),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: selected ? AppThemeColors.emeraldCard.resolve(context) : AppThemeColors.slateCard.resolve(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppThemeColors.emeraldBorder.resolve(context) : AppThemeColors.slateBorder.resolve(context),
                  ),
                ),
                child: Text(
                  unit.name,
                  style: TextStyle(
                    color: selected ? AppThemeColors.primary.resolve(context) : AppThemeColors.muted.resolve(context),
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
