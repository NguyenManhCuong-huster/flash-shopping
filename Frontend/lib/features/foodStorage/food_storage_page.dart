import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/info_row.dart';
import '../shopping/shopping.dart';
import '../shopping/shopping_service.dart';
import '../food/food.dart';
import '../food/food_service.dart';
import '../fridge/fridge_item.dart';
import 'food_storage_view_model.dart';
import '../fridge/add_purchased_item_to_fridge_modal.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/async_section.dart';
import '../../core/utils/format.dart';

class FoodStoragePage extends StatelessWidget {
  const FoodStoragePage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        FoodStorageViewModel(c.read<ShoppingService>(), c.read<FoodService>())
          ..load(),
    child: const _FoodStorageView(),
  );
}

class _FoodStorageView extends StatefulWidget {
  const _FoodStorageView();

  @override
  State<_FoodStorageView> createState() => _FoodStorageViewState();
}

class _FoodStorageViewState extends State<_FoodStorageView> {
  Timer? _debounceSearch;

  @override
  void dispose() {
    _debounceSearch?.cancel();
    super.dispose();
  }

  int? _filterCategoryId;
  String _query = '';

  List<ShoppingItem> _filterItems(List<ShoppingItem> items) {
    final q = _query.trim().toLowerCase();
    return items.where((item) {
      final matchesCategory =
          _filterCategoryId == null ||
          item.food.category.id == _filterCategoryId;
      final matchesSearch = item.food.name.toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FoodStorageViewModel>();
    final items = _filterItems(vm.purchasedItems);

    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        extendBody: true,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(vm),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchField(),
                      const SizedBox(height: 16),
                      _buildFilterBar(vm.categories),
                      const SizedBox(height: 16),
                      _buildFoodStorageSection(vm, items),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(FoodStorageViewModel vm) {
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
            'Kho thực phẩm',
            style: TextStyle(
              color: AppThemeColors.title.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(8),
          hintText: 'Tìm kiếm thực phẩm...',
          hintStyle: TextStyle(
            color: AppThemeColors.mutedText.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            LucideIcons.search,
            size: 16,
            color: AppThemeColors.mutedText.resolve(context),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(
              color: AppThemeColors.slateBorder.resolve(context),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(
              color: AppThemeColors.primary.resolve(context),
            ),
          ),
          filled: true,
          fillColor: AppThemeColors.surface.resolve(context),
        ),
        style: TextStyle(
          color: AppThemeColors.text.resolve(context),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        onChanged: (value) {
          _debounceSearch?.cancel();
          _debounceSearch = Timer(const Duration(milliseconds: 300), () {
            if (mounted) setState(() => _query = value);
          });
        },
      ),
    );
  }

  Widget _buildFilterBar(List<NamedItem>? categories) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 32,
      child: ListView.separated(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemCount: (categories?.length ?? 0) + 1,
        itemBuilder: (context, index) {
          final category = index == 0 ? null : categories![index - 1];
          return _buildFilterItem(category);
        },
      ),
    );
  }

  Widget _buildFilterItem(NamedItem? category) {
    final isSelected = _filterCategoryId == category?.id;
    return GestureDetector(
      onTap: () => setState(() => _filterCategoryId = category?.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.primary.resolve(context)
              : AppThemeColors.surface.resolve(context),
          border: Border.all(
            color: isSelected
                ? AppThemeColors.primary.resolve(context)
                : AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          category?.name ?? 'Tất cả',
          style: TextStyle(
            color: isSelected
                ? AppColor.white
                : AppThemeColors.mutedText.resolve(context),
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildFoodStorageSection(
    FoodStorageViewModel vm,
    List<ShoppingItem> items,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Thực phẩm đã mua', subtitle: '${items.length} món'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: items.isEmpty,
            onRetry: () => vm.load(),
            emptyText: 'Chưa có thực phẩm nào trong kho.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildFoodStorageCard(vm, item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodStorageCard(FoodStorageViewModel vm, ShoppingItem item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CategoryType.getCategoryTypeFromId(
                    item.food.category.id,
                  ).badgeColor.resolve(context),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  CategoryType.getCategoryTypeFromId(
                    item.food.category.id,
                  ).icon,
                  size: 16,
                  color: CategoryType.getCategoryTypeFromId(
                    item.food.category.id,
                  ).color.resolve(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.food.name,
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.note != null && item.note!.isNotEmpty)
                      Text(
                        item.note!,
                        style: TextStyle(
                          color: AppThemeColors.text.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${item.quantity} ${item.food.unit.name}',
                style: TextStyle(
                  color: AppThemeColors.primary.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Ngày mua',
            value: item.purchasedAt != null
                ? FormatUtils.formatDate(item.purchasedAt!)
                : 'Không có',
          ),
          const SizedBox(height: 12),
          OutlineButton(
            onPressed: () async {
              final submitData =
                  await showBaseModalBottomSheet<AddPurchasedItemSubmitData>(
                    context: context,
                    title: 'Lưu trữ thực phẩm',
                    icon: LucideIcons.groceries,
                    subtitle: 'Cần lưu trữ ${item.quantity} ${item.food.unit.name} ${item.food.name}',
                    child: AddPurchasedItemToFridgeModal(
                      shoppingItemId: item.id,
                      food: item.food,
                      quantity: item.purchasedQuantity ?? item.quantity,
                      purchasedAt: item.purchasedAt,
                      note: item.note,
                    ),
                  );

              if (submitData == null || !context.mounted) return;

              final ok = await runAction(context, () async {
                await vm.addItemToFridge(item, submitData);
                return true;
              }, success: 'Đã lưu trữ thực phẩm thành công');

              if (ok == true) {
                vm.load();
              }
            },
            backgroundColor: AppThemeColors.amberCard.resolve(context),
            borderColor: AppThemeColors.amberBorder.resolve(context),
            label: 'Lưu trữ',
            labelColor: AppThemeColors.secondary.resolve(context),
            borderRadius: 4,
          ),
        ],
      ),
    );
  }
}
