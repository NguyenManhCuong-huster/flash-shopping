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
<<<<<<< HEAD
import '../food/food_picker_modal.dart';
import '../food/food_service.dart';
import '../food/food_view_model.dart';
import 'shopping.dart';
=======
import 'shopping_service.dart';
import 'shopping.dart';
import 'shopping_session_view_model.dart';
import '../../core/api_client.dart';
import '../food/food_service.dart';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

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
<<<<<<< HEAD
=======
  List<Food> _searchResults = [];
  List<Food> _foods = [];
  List<NamedItem> _categories = [];
  List<NamedItem> _units = [];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  /// Thực phẩm của nhóm + danh mục, đơn vị dùng chung (để tạo thực phẩm mới ngay khi thêm món).
  Future<void> _loadCatalog() async {
    final food = context.read<FoodService>();
    try {
      final r = await Future.wait([food.listFoods(), food.categories(), food.units()]);
      if (!mounted) return;
      setState(() {
        _foods = (r[0] as Paged<Food>).items;
        _categories = r[1] as List<NamedItem>;
        _units = r[2] as List<NamedItem>;
      });
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
  }
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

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
<<<<<<< HEAD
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
=======
    final results = _foods
        .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    setState(() {
      _searchResults = results.take(8).toList();
    });
  }

  void _selectFood(Food food) {
    setState(() {
      _selectedFood = food;
      _nameController.text = food.name;
      _searchResults = [];
      _selectedUnit = _units.where((u) => u.name == food.unit.name).firstOrNull;
    });
  }

  Future<void> _submit() async {
    final foodName = _nameController.text.trim();
    final quantity = double.tryParse(_quantityController.text) ?? 1;
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();
    if (foodName.isEmpty) return;

    if (_selectedFood == null && (_selectedCategory == null || _selectedUnit == null)) {
      showMessage(context, 'Thực phẩm mới: hãy chọn danh mục và đơn vị', error: true);
      return;
    }
    final vm = context.read<ShoppingSessionDetailViewModel>();
    final ItemBatchResult r;
    try {
      r = await vm.addItem(
      sessionId: vm.shoppingSessionId,
      foodId: _selectedFood?.id,
      foodName: foodName,
      categoryId: _selectedCategory?.id,
      unitId: _selectedUnit?.id,
      quantity: quantity,
      note: note,
    );
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
      return;
    }

    if (!mounted) return;
    Navigator.pop(context);

    if (r.failed.isEmpty) {
      showMessage(context, 'Đã thêm $foodName');
    } else {
      showMessage(
        context,
        'Không thêm được: ${r.failed.map((f) => f.message).join(', ')}',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShoppingSessionDetailViewModel>();
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFoodSearchSection(),
          const SizedBox(height: 16),
          _buildCategorySection(_categories),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 3,
                child: CustomTextFormField(
                  labelText: 'Số lượng & đơn vị',
                  hintText: 'Nhập số lượng',
                  controller: _quantityController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],

                  validator: (v) => Validators.quantity(v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: CustomDropdownField<NamedItem>(
                  hintText: 'Chọn đơn vị',
                  value: _selectedUnit,
                  items: _units,
                  itemLabel: (unit) => unit.name,
                  onChanged: (unit) => setState(() => _selectedUnit = unit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Ghi chú (tùy chọn)',
            hintText: 'Nhập ghi chú cho phiên mua sắm (nếu cần)',
            controller: _noteController,
            maxLines: 3,
            maxLength: 1000,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: vm.saving,
            onPressed: _submit,
            label: 'Thêm vào danh sách',
          ),
        ],
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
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
<<<<<<< HEAD
      ),
=======
        if (_searchResults.isEmpty &&
            _nameController.text.isNotEmpty &&
            _selectedFood == null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Món hay mua',
                style: TextStyle(
                  color: AppColor.gray600,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final food in _foods.take(6))
                    ChoiceChip(
                      label: Text(food.name),
                      selected: _selectedFood?.id == food.id,
                      onSelected: (selected) =>
                          selected ? _selectFood(food) : null,
                    ),
                ],
              ),
            ],
          ),
        ],
        if (_searchResults.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _searchResults.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final food = _searchResults[index];
                return ListTile(
                  leading: const Icon(LucideIcons.circle, size: 16),
                  title: Text(food.name),
                  subtitle: Text('${food.category.name} • ${food.unit.name}'),
                  onTap: () => _selectFood(food),
                );
              },
            ),
          ),
        if (_searchResults.isEmpty &&
            _nameController.text.isNotEmpty &&
            _selectedFood == null)
          const Text(
            'Chưa có trong danh sách. Nhập tiếp để tạo món mới.',
            style: TextStyle(
              color: AppColor.gray600,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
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
<<<<<<< HEAD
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
=======
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              return _buildCategorySelector(category);
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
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
                      size: 24,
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
                    size: 24,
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
