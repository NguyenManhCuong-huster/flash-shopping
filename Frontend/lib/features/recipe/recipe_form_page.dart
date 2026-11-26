import 'package:di_cho_tien_loi/core/widgets/buttons/outline_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'recipe.dart';
import '../food/food.dart';
import '../food/food_service.dart';
import '../food/food_view_model.dart';
import '../food/food_picker_modal.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/custom_text_button.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';

class _Ingredient {
  final int foodId;
  final String? foodName;
  final String? unit;
  final TextEditingController quantityController;
  bool isMainIngredient;
  _Ingredient(
    this.foodId,
    this.foodName,
    this.unit,
    double quantity, {
    this.isMainIngredient = false,
  }) : quantityController = TextEditingController(text: quantity.toString());
  void dispose() {
    quantityController.dispose();
  }
}

class _Step {
  _Step(String title, String description)
    : titleController = TextEditingController(text: title),
      descriptionController = TextEditingController(text: description);

  final TextEditingController titleController;
  final TextEditingController descriptionController;

  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
  }
}

class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({super.key, this.recipe});
  final Recipe? recipe;
  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _cookTimeController;
  late final TextEditingController _servingsController;
  final List<_Ingredient> _ingredients = [];
  final List<_Step> _steps = [];
  bool get isEdit => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    _nameController = TextEditingController(text: recipe?.name ?? '');
    _descController = TextEditingController(text: recipe?.description ?? '');
    _cookTimeController = TextEditingController(
      text: recipe?.cookingTimeMinutes?.toString() ?? '',
    );
    _servingsController = TextEditingController(
      text: recipe?.servings?.toString() ?? '',
    );
    _ingredients.addAll(
      recipe?.ingredients.map(
            (ingredient) => _Ingredient(
              ingredient.foodId,
              ingredient.foodName,
              ingredient.unit,
              ingredient.quantity,
              isMainIngredient: ingredient.isMainIngredient,
            ),
          ) ??
          [],
    );
    _steps.addAll(
      recipe?.steps.map((s) => _Step(s.title, s.description)) ?? [],
    );
  }

  void _addIngredient(
    int foodId,
    String? foodName,
    String? unit,
    double quantity,
  ) {
    if (_ingredients.any((i) => i.foodId == foodId)) {
      return showMessage(
        context,
        'Nguyên liệu đã có trong danh sách',
        error: true,
      );
    }
    setState(() {
      _ingredients.add(_Ingredient(foodId, foodName, unit, quantity));
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      _ingredients[index].dispose();
      _ingredients.removeAt(index);
    });
  }

  void _addStep() {
    setState(() {
      _steps.add(_Step('', ''));
    });
  }

  void _reorderStep(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final step = _steps.removeAt(oldIndex);
      _steps.insert(newIndex, step);
    });
  }

  void _removeStep(int index) {
    setState(() {
      _steps[index].dispose();
      _steps.removeAt(index);
    });
  }

  void _submit() {
    if (_form.currentState?.validate() != true) return;
    final ingredients = <RecipeIngredient>[];

    for (final ingredient in _ingredients) {
      final quantity = double.tryParse(
        ingredient.quantityController.text.trim(),
      );
      if (quantity == null || quantity <= 0) {
        return;
      }
      ingredients.add(
        RecipeIngredient(
          foodId: ingredient.foodId,
          foodName: ingredient.foodName,
          unit: ingredient.unit,
          quantity: quantity,
          isMainIngredient: ingredient.isMainIngredient,
        ),
      );
    }

    final steps = _steps.asMap().entries.map((entry) {
      final index = entry.key;
      final step = entry.value;

      return RecipeStep(
        stepNumber: index + 1,
        title: step.titleController.text.trim(),
        description: step.descriptionController.text.trim(),
      );
    }).toList();

    final submitData = RecipeSubmitData(
      recipeId: widget.recipe?.id,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      cookingTimeMinutes: int.tryParse(_cookTimeController.text.trim()),
      servings: int.tryParse(_servingsController.text.trim()),
      ingredients: ingredients,
      steps: steps,
    );
    Navigator.pop(context, submitData);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _cookTimeController.dispose();
    _servingsController.dispose();
    for (final ingredient in _ingredients) {
      ingredient.dispose();
    }
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.emerald50,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildHeader(context),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRecipeImageSection(),
                      const SizedBox(height: 16),
                      _buildRecipeInfoSection(),
                      const SizedBox(height: 16),
                      _buildIngredientSection(_ingredients),
                      const SizedBox(height: 16),
                      _buildStepSection(_steps),
                      const SizedBox(height: 8),
                      _buildSaveButton(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          Text(
            isEdit ? 'Chỉnh sửa công thức' : 'Thêm công thức mới',
            style: TextStyle(
              color: AppColor.gray800,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.save,
            onTap: _submit,
          ), // Placeholder for alignment
        ],
      ),
    );
  }

  Widget _buildRecipeImageSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          // Handle image selection
        },
        child: Container(
          width: double.infinity,
          height: 160,
          decoration: BoxDecoration(
            color: AppColor.gray50,
            border: Border.all(color: AppColor.gray200),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.image, size: 48, color: AppColor.gray500),
              const SizedBox(height: 8),
              Text(
                'Chọn ảnh cho công thức',
                style: TextStyle(
                  color: AppColor.gray600,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeInfoSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Thông tin công thức'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColor.white,
              border: Border.all(color: AppColor.gray200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                CustomTextFormField(
                  labelText: 'Tên công thức món ăn',
                  required: true,
                  hintText: 'Nhập tên công thức',
                  controller: _nameController,
                  validator: (v) =>
                      Validators.required(v, 'Tên món') ??
                      Validators.maxLength(v, 150, 'Tên món'),
                ),
                const SizedBox(height: 8),
                CustomTextFormField(
                  labelText: 'Mô tả công thức',
                  required: true,
                  hintText: 'Nhập mô tả cho món ăn',
                  controller: _descController,
                  maxLines: 2,
                  maxLength: 500,
                  validator: (v) =>
                      Validators.required(v, 'Mô tả') ??
                      Validators.maxLength(v, 500, 'Mô tả'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        labelText: 'Thời gian nấu (phút)',
                        required: true,
                        hintText: 'Nhập thời gian nấu (tùy chọn)',
                        controller: _cookTimeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*'),
                          ),
                        ],
                        validator: (v) =>
                            Validators.required(v, 'Thời gian nấu'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomTextFormField(
                        labelText: 'Khẩu phần',
                        required: true,
                        hintText: 'Nhập số khẩu phần (tùy chọn)',
                        controller: _servingsController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*'),
                          ),
                        ],
                        validator: (v) =>
                            Validators.required(v, 'Số khẩu phần'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientSection(List<_Ingredient> ingredients) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Nguyên liệu', subtitle: '${ingredients.length} món'),
          const SizedBox(height: 8),
          OutlineButton(
            onPressed: () async {
              final food = await showBaseModalBottomSheet<Food>(
                context: context,
                title: 'Chọn nguyên liệu',
                icon: LucideIcons.packagePlus,
                subtitle: 'Thêm nguyên liệu cho công thức',
                isScrollable: false,
                child: ChangeNotifierProvider(
                  create: (context) =>
                      FoodsViewModel(context.read<FoodService>())..initPicker(),
                  child: const FoodPickerModal(),
                ),
              );
              if (food != null && mounted) {
                _addIngredient(food.id, food.name, food.unit.name, 1);
              }
            },
            backgroundColor: AppColor.amber50,
            label: 'Thêm nguyên liệu',
            labelColor: AppColor.amber500,
          ),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ingredients.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final ingredient = ingredients[index];
              return _buildIngredientCard(ingredient);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientCard(_Ingredient ingredient) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.gray200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ingredient.foodName ?? 'Tên thực phẩm',
                  style: const TextStyle(
                    color: AppColor.gray800,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: CustomTextFormField(
                  textAlign: TextAlign.right,
                  suffixText: ingredient.unit ?? '--',
                  controller: ingredient.quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Bắt buộc'
                      : Validators.quantity(v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomTextButton(
                onPressed: () {
                  setState(() {
                    ingredient.isMainIngredient = !ingredient.isMainIngredient;
                  });
                },
                label: ingredient.isMainIngredient
                    ? 'Nguyên liệu chính'
                    : 'Đặt làm nguyên liệu chính',
                icon: ingredient.isMainIngredient
                    ? LucideIcons.squareCheckBig
                    : LucideIcons.square,
                iconColor: ingredient.isMainIngredient
                    ? AppColor.emerald500
                    : AppColor.gray500,
              ),
              IconButton(
                onPressed: () {
                  _removeIngredient(_ingredients.indexOf(ingredient));
                },
                icon: const Icon(
                  LucideIcons.trash2,
                  size: 20,
                  color: AppColor.red500,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepSection(List<_Step> steps) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Các bước thực hiện', subtitle: '${steps.length} bước'),
          const SizedBox(height: 8),
          OutlineButton(
            onPressed: _addStep,
            backgroundColor: AppColor.amber50,
            label: 'Thêm bước thực hiện',
            labelColor: AppColor.amber500,
          ),
          const SizedBox(height: 8),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: _reorderStep,
            itemCount: steps.length,
            itemBuilder: (context, index) {
              final step = steps[index];
              return _buildStepCard(step, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(_Step step, int index) {
    return Container(
      key: ObjectKey(step),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.gray200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColor.amber500,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Bước ${index + 1}',
                  style: const TextStyle(
                    color: AppColor.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _removeStep(index),
                    icon: const Icon(
                      LucideIcons.trash2,
                      size: 20,
                      color: AppColor.red500,
                    ),
                    tooltip: 'Xóa bước',
                  ),
                  ReorderableDelayedDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        LucideIcons.gripVertical,
                        size: 20,
                        color: AppColor.gray500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          CustomTextFormField(
            labelText: 'Tên bước thực hiện',
            required: true,
            hintText: 'Nhập tên bước thực hiện',
            controller: step.titleController,
            validator: (v) =>
                Validators.required(v, 'Tên bước') ??
                Validators.maxLength(v, 50, 'Tên bước'),
          ),
          const SizedBox(height: 8),
          CustomTextFormField(
            labelText: 'Mô tả bước thực hiện',
            required: true,
            hintText: 'Nhập mô tả cho bước thực hiện',
            controller: step.descriptionController,
            maxLines: 3,
            maxLength: 500,
            validator: (v) => Validators.required(v, 'Mô tả bước'),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: PrimaryButton(
        saving: false,
        onPressed: _submit,
        label: 'Lưu công thức',
      ),
    );
  }
}
