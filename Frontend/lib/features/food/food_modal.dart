import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_colors.dart';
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
            const Text(
              'Danh mục',
              style: TextStyle(
                color: AppColor.gray600,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(width: 4),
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
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            final selected = selectedCategory?.id == category.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = category),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: selected ? AppColor.emerald50 : AppColor.gray50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? AppColor.emerald500 : AppColor.gray200,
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
                      ).color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      category.name,
                      style: TextStyle(
                        color: selected ? AppColor.primary : AppColor.gray600,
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
          const Text(
            'Đơn vị',
            style: TextStyle(
              color: AppColor.gray600,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 4),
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
          spacing: 8,
          runSpacing: 8,
          children: units.map((unit) {
            final selected = selectedUnit?.id == unit.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedUnit = unit),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: selected ? AppColor.emerald50 : AppColor.gray50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? AppColor.emerald500 : AppColor.gray200,
                  ),
                ),
                child: Text(
                  unit.name,
                  style: TextStyle(
                    color: selected ? AppColor.primary : AppColor.gray600,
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
