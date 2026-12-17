import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'food.dart';
import 'food_view_model.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/custom_text_form_field.dart';

class FoodPickerModal extends StatefulWidget {
  const FoodPickerModal({super.key});
  @override
  State<FoodPickerModal> createState() => _FoodPickerModalState();
}

class _FoodPickerModalState extends State<FoodPickerModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _searchController;
  NamedItem? _selectedCategory;
  NamedItem? _selectedUnit;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  void _onSearchChanged(String query, FoodsViewModel vm) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => vm.searchPicker(query),
    );
  }

  Future<void> _submit(FoodsViewModel vm) async {
    if (_form.currentState?.validate() != true) return;

    final category = vm.selectedCategory;
    final unit = vm.selectedUnit;
    if (category == null || unit == null) return;

    final food = await vm.quickCreateFood(
      FoodSubmitData(name: vm.pickerQuery, category: category, unit: unit),
    );

    if (food != null && mounted) {
      Navigator.pop(context, food);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FoodsViewModel>();
    final foods = vm.pickerFoods;
    final bool hasExactMatch = vm.pickerFoods.any(
      (f) => f.name.toLowerCase() == vm.pickerQuery.toLowerCase(),
    );
    final bool shouldShowCreate =
        vm.showCreateForm ||
        (vm.pickerFoods.isEmpty && !vm.loading && vm.pickerQuery.isNotEmpty);

    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextFormField(
            controller: _searchController,
            prefixIcon: LucideIcons.search,
            hintText: 'Tìm theo tên thực phẩm...',
            suffixIcon: vm.pickerQuery.isNotEmpty ? LucideIcons.x : null,
            suffixIconOnTap: () {
              _searchController.clear();
              _debounce?.cancel();
              vm.searchPicker('');
            },
            onChanged: (v) => _onSearchChanged(v, vm),
          ),
          const SizedBox(height: 16),
          if (vm.loading || vm.saving)
            LinearProgressIndicator(
              minHeight: 2,
              color: AppThemeColors.primary.resolve(context),
            ),
          if (vm.loadError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                vm.loadError!,
                style: const TextStyle(color: AppColor.red500, fontSize: 13),
              ),
            ),
          Flexible(
            child: shouldShowCreate
                ? _buildQuickCreateSection(vm)
                : _buildFoodsSection(vm, foods, hasExactMatch),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodsSection(
    FoodsViewModel vm,
    List<Food> foods,
    bool hasExactMatch,
  ) {
    if (foods.isEmpty && !vm.loading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.search,
              size: 48,
              color: AppThemeColors.muted.resolve(context),
            ),
            const SizedBox(height: 16),
            Text(
              vm.pickerQuery.isEmpty
                  ? 'Nhập tên thực phẩm để tìm kiếm'
                  : 'Không tìm thấy thực phẩm nào',
              style: TextStyle(
                color: AppThemeColors.muted.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    final bool showAddOption = vm.pickerQuery.isNotEmpty && !hasExactMatch;

    return ListView.separated(
      padding: EdgeInsets.zero,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemCount: foods.length + (showAddOption ? 1 : 0),
      itemBuilder: (context, index) {
        if (showAddOption && index == foods.length) {
          return GestureDetector(
            onTap: () => vm.setShowCreateForm(true),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColor.amber50,
                border: Border.all(color: AppColor.amber500),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tạo thực phẩm mới',
                          style: TextStyle(
                            color: AppColor.amber600,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Thực phẩm "${vm.pickerQuery}" chưa có trong danh mục',
                          style: TextStyle(
                            color: AppThemeColors.muted.resolve(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 24,
                    color: AppColor.amber500,
                  ),
                ],
              ),
            ),
          );
        }
        final food = foods[index];
        return _buildFoodCard(food);
      },
    );
  }

  Widget _buildFoodCard(Food food) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, food),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppThemeColors.surface.resolve(context),
          border: Border.all(
            color: AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: CategoryType.getCategoryTypeFromId(
                  food.category.id,
                ).badgeColor.resolve(context),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                CategoryType.getCategoryTypeFromId(food.category.id).icon,
                size: 24,
                color: CategoryType.getCategoryTypeFromId(
                  food.category.id,
                ).color.resolve(context),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                food.name,
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              food.unit.name,
              style: TextStyle(
                color: AppThemeColors.muted.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCreateSection(FoodsViewModel vm) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppThemeColors.amberCard.resolve(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppThemeColors.amberBorder.resolve(context),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.info,
                  size: 24,
                  color: AppColor.amber500,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                      children: [
                        const TextSpan(text: 'Thực phẩm '),
                        TextSpan(
                          text: '"${vm.pickerQuery}"',
                          style: TextStyle(
                            color: AppColor.amber600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(
                          text:
                              ' chưa có trong danh mục. Chọn loại thực phẩm và đơn vị tính để tạo nhanh.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Danh mục thực phẩm',
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: vm.categories.map((category) {
              final selected = vm.selectedCategory?.id == category.id;
              return GestureDetector(
                onTap: () => vm.selectCategory(category),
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
                          color: selected
                              ? AppThemeColors.primary.resolve(context)
                              : AppThemeColors.muted.resolve(context),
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
          const SizedBox(height: 16),
          Text(
            'Đơn vị tính',
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: vm.units.map((unit) {
              final selected = vm.selectedUnit?.id == unit.id;
              return GestureDetector(
                onTap: () => vm.selectUnit(unit),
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
                      color: selected
                          ? AppThemeColors.primary.resolve(context)
                          : AppThemeColors.muted.resolve(context),
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: vm.saving,
            onPressed: () => _submit(vm),
            label: 'Tạo & Chọn "${vm.pickerQuery}"',
          ),
          if (vm.pickerFoods.isNotEmpty) ...[
            const SizedBox(height: 8),
            OutlineButton(
              onPressed: () => vm.setShowCreateForm(false),
              label: 'Quay lại danh sách thực phẩm',
            ),
          ],
        ],
      ),
    );
  }
}
