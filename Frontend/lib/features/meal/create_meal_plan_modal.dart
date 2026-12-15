import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'meal_plan.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_form_page.dart';
import '../recipe/recipe_view_model.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/utils/app_colors.dart';
<<<<<<< HEAD
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/custom_text_form_field.dart';
=======
import '../../core/utils/format.dart';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/filter_item.dart';

/// Form lên lịch bữa ăn: chỉ thu thập dữ liệu và trả về [MealPlanSubmitData].
/// Cần [RecipePickerViewModel] do trang gọi form cung cấp (tìm công thức).
class CreateMealPlanModal extends StatefulWidget {
  const CreateMealPlanModal({super.key, required this.date});
  final DateTime date;

  @override
  State<CreateMealPlanModal> createState() => _CreateMealPlanModalState();
}

<<<<<<< HEAD
class _CreateMealPlanModalState extends State<CreateMealPlanModal> {
  final TextEditingController _searchController = TextEditingController();
  MealPeriod _mealPeriod = MealPeriod.breakfast;
  Recipe? _recipe;
  RecipeSubmitData? _newRecipe;
  Timer? _debounce;

  void _onSearchChanged(String query, RecipePickerViewModel vm) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => vm.searchPicker(query),
    );
  }

  Future<void> _navigateToCreateRecipe() async {
    final submitData = await pushPage<RecipeSubmitData>(
      context,
      const RecipeFormPage(),
    );
    if (submitData == null || !mounted) return;
    setState(() {
      _newRecipe = submitData;
      _recipe = null;
    });
  }

  void _submit() {
    if (_recipe == null && _newRecipe == null) {
      return showToastMessage(context, 'Hãy chọn công thức món ăn', error: true);
=======
class _MealPlanForm extends StatefulWidget {
  const _MealPlanForm({required this.date});
  final DateTime date;
  @override
  State<_MealPlanForm> createState() => _MealPlanFormState();
}

class _MealPlanFormState extends State<_MealPlanForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController();
  late final TextEditingController _dateController = TextEditingController(
    text: FormatUtils.formatDate(widget.date),
  );
  late DateTime _date = widget.date;
  MealPeriod _mealPeriod = MealPeriod.breakfast;
  Recipe? _recipe;
  bool _saving = false;

  Future<void> _submit() async {
    if (_recipe == null) {
      return showMessage(context, 'Hãy chọn một món (công thức)', error: true);
    }
    setState(() => _saving = true);

    final vm = context.read<CreateMealPlanModalViewModel>();
    try {
      await vm.createMealPlan(
        recipe: _recipe!,
        date: _date,
        period: _mealPeriod,
      );
      if (!mounted) return;
      showMessage(
        context,
        'Đã thêm vào kế hoạch. Có thể kiểm tra nguyên liệu từ lịch bữa ăn.',
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == '00005') {
        Navigator.pop(context);
      } else {
        showMessage(
          context,
          e.message,
          error: true,
          retry: e.network ? _submit : null,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    }
    Navigator.pop(
      context,
      MealPlanSubmitData(
        recipeId: _recipe?.id,
        newRecipe: _recipe == null ? _newRecipe : null,
        date: widget.date,
        mealPeriod: _mealPeriod,
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipePickerViewModel>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMealPeriodSelector(),
        const SizedBox(height: 16),
        _buildRecipeSelector(vm),
        const SizedBox(height: 16),
        PrimaryButton(
          saving: false,
          onPressed: _submit,
          label: 'Tạo kế hoạch bữa ăn',
        ),
        const SizedBox(height: 8),
        Text(
          'Lập lịch bữa ăn không đồng nghĩa với việc mua nguyên liệu. Hãy kiểm tra nguyên liệu trong tủ lạnh và danh sách mua sắm.',
          style: TextStyle(
            color: AppThemeColors.muted.resolve(context),
            fontSize: 12,
            fontWeight: FontWeight.w400,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMealPeriodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chọn bữa ăn',
          style: TextStyle(
            color: AppThemeColors.muted.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppThemeColors.surface.resolve(context),
            border: Border.all(
              color: AppThemeColors.slateBorder.resolve(context),
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              for (final period in MealPeriod.values) ...[
                if (period != MealPeriod.values.first) const SizedBox(width: 4),
                Expanded(
                  child: FilterItem(
                    label: period.label,
                    isSelected: _mealPeriod == period,
                    onSelected: () => setState(() => _mealPeriod = period),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

<<<<<<< HEAD
  Widget _buildRecipeSelector(RecipePickerViewModel vm) {
    final recipes = vm.pickerRecipes;
    final bool hasExactMatch = recipes.any(
      (r) => r.name.toLowerCase() == vm.pickerQuery.toLowerCase(),
    );
    final bool shouldShowCreate =
        recipes.isEmpty && !vm.loading && vm.pickerQuery.isNotEmpty;
    final bool showAddOption = vm.pickerQuery.isNotEmpty && !hasExactMatch;

=======
  Widget _buildRecipeSection(CreateMealPlanModalViewModel vm) {
    final List<Recipe> recipes = vm.recipes;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chọn công thức món ăn',
          style: TextStyle(
            color: AppThemeColors.muted.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        if (_newRecipe != null) ...[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppThemeColors.primary
                  .resolve(context)
                  .withValues(alpha: 0.06),
              border: Border.all(
                color: AppThemeColors.primary.resolve(context),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Công thức mới: ${_newRecipe!.name}',
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  LucideIcons.circleCheck,
                  size: 20,
                  color: AppThemeColors.primary.resolve(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        CustomTextFormField(
          controller: _searchController,
          prefixIcon: LucideIcons.search,
          hintText: 'Tìm theo tên công thức...',
          suffixIcon: vm.pickerQuery.isNotEmpty ? LucideIcons.x : null,
          suffixIconOnTap: () {
            _searchController.clear();
            _debounce?.cancel();
            vm.searchPicker('');
          },
          onChanged: (v) => _onSearchChanged(v, vm),
        ),
        const SizedBox(height: 16),
        if (vm.loading)
          LinearProgressIndicator(
            minHeight: 2,
            color: AppThemeColors.primary.resolve(context),
          ),
        if (vm.loadError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              vm.loadError!,
              style: const TextStyle(color: AppColor.red500, fontSize: 13),
            ),
          ),
        if (shouldShowCreate)
          Column(
            children: [
              Icon(
                LucideIcons.search,
                size: 40,
                color: AppThemeColors.muted.resolve(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Không tìm thấy công thức "${vm.pickerQuery}"',
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
              OutlineButton(
                onPressed: _navigateToCreateRecipe,
                backgroundColor: AppThemeColors.amberCard.resolve(context),
                borderColor: AppThemeColors.amberBorder.resolve(context),
                label: 'Tạo công thức mới',
                labelColor: AppThemeColors.secondary.resolve(context),
              ),
            ],
          )
        else if (recipes.isEmpty && !vm.loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 40,
                    color: AppThemeColors.muted.resolve(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vm.pickerQuery.isEmpty
                        ? 'Nhập tên công thức để tìm kiếm'
                        : 'Không tìm thấy công thức nào',
                    style: TextStyle(
                      color: AppThemeColors.muted.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: recipes.length + (showAddOption ? 1 : 0),
              itemBuilder: (context, index) {
                if (showAddOption && index == recipes.length) {
                  return _buildCreateRecipeOption(vm);
                }
                return _buildRecipeItemCard(recipes[index]);
              },
            ),
          ),
      ],
    );
  }

<<<<<<< HEAD
  Widget _buildCreateRecipeOption(RecipePickerViewModel vm) {
=======
  Widget _buildRecipeCard(Recipe recipe) {
    final isSelected = _recipe?.id == recipe.id;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return GestureDetector(
      onTap: _navigateToCreateRecipe,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppThemeColors.amberCard.resolve(context),
          border: Border.all(
            color: AppThemeColors.amberBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tạo công thức mới',
                    style: TextStyle(
                      color: AppColor.amber600,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Công thức "${vm.pickerQuery}" chưa có trong danh mục',
                    style: TextStyle(
                      color: AppThemeColors.muted.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: AppColor.amber500,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeItemCard(Recipe recipe) {
    final isSelected = _recipe?.id == recipe.id;
    return GestureDetector(
      onTap: () => setState(() {
        _recipe = recipe;
        _newRecipe = null;
      }),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.emeraldCard.resolve(context)
              : AppThemeColors.slateCard.resolve(context),
          border: Border.all(
            color: isSelected
                ? AppThemeColors.emeraldBorder.resolve(context)
                : AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.description.isNotEmpty
                        ? recipe.description
                        : 'Không có mô tả',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppThemeColors.muted.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected ? LucideIcons.circleCheck : LucideIcons.circle,
              size: 20,
              color: isSelected
                  ? AppThemeColors.primary.resolve(context)
                  : AppThemeColors.muted.resolve(context),
            ),
          ],
        ),
      ),
    );
  }
}
