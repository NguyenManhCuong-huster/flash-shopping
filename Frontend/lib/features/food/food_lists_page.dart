import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'food_service.dart';
import '../auth/session_service.dart';
import 'food.dart';
import 'food_modal.dart';
import 'food_view_model.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/confirm_dialog.dart';

class FoodsPage extends StatelessWidget {
  const FoodsPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => FoodsViewModel(c.read<FoodService>())..load(),
    child: const _FoodsView(),
  );
}

class _FoodsView extends StatefulWidget {
  const _FoodsView();
  @override
  State<_FoodsView> createState() => _FoodsViewState();
}

class _FoodsViewState extends State<_FoodsView> {
  Timer? _debounceSearch;

  @override
  void dispose() {
    _debounceSearch?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FoodsViewModel>();
    final foods = vm.foods;
    final isLeader = context.watch<SessionService>().isLeader;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: vm.refresh,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildSearchField(vm),
                        const SizedBox(height: 16),
                        _buildFilterBar(vm, vm.categories),
                        const SizedBox(height: 16),
                        _buildFoodsSection(vm, isLeader, foods),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, FoodsViewModel vm) {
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
            'Thực phẩm của nhóm',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.plus,
            onTap: () async {
              final submitData = await showBaseModalBottomSheet<FoodSubmitData>(
                context: context,
                title: 'Thêm thực phẩm',
                icon: LucideIcons.groceries,
                subtitle: 'Thêm thực phẩm mới cho nhóm',
                child: ChangeNotifierProvider.value(
                  value: vm,
                  child: FoodModal(),
                ),
              );
              if (submitData == null || !context.mounted) return;
              final ok = await runAction(context, () async {
                await vm.saveFood(submitData);
                return true;
              }, success: 'Đã thêm thực phẩm mới');

              if (ok == true) {
                vm.load();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(FoodsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(12),
          hintText: 'Tìm kiếm thực phẩm...',
          hintStyle: TextStyle(
            color: AppThemeColors.mutedText.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            LucideIcons.search,
            color: AppThemeColors.mutedText.resolve(context),
            size: 16,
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
            vm.query = value;
            vm.load();
          });
        },
      ),
    );
  }

  Widget _buildFilterBar(FoodsViewModel vm, List<NamedItem>? categories) {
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
          return _buildFilterItem(category, vm);
        },
      ),
    );
  }

  Widget _buildFilterItem(NamedItem? category, FoodsViewModel vm) {
    final isSelected = vm.category == category;
    return GestureDetector(
      onTap: () => vm.setCategory(category),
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

  Widget _buildFoodsSection(
    FoodsViewModel vm,
    bool isLeader,
    List<Food> foods,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SectionTitle(
            'Danh sách thực phẩm',
            subtitle: '${foods.length} thực phẩm',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: foods.isEmpty,
            onRetry: vm.load,
            emptyText:
                'Không có thực phẩm nào được tìm thấy. Vui lòng thử lại.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: foods.length,
              itemBuilder: (context, index) {
                final food = foods[index];
                return _buildFoodCard(vm, isLeader, food);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodCard(FoodsViewModel vm, bool isLeader, Food food) {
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: CategoryType.getCategoryTypeFromId(
                food.category.id,
              ).badgeColor.resolve(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              CategoryType.getCategoryTypeFromId(food.category.id).icon,
              size: 16,
              color: CategoryType.getCategoryTypeFromId(
                food.category.id,
              ).color.resolve(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Đơn vị: ${food.unit.name}',
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (isLeader) ...[
            const SizedBox(width: 12),
            IconButton(
              onPressed: () async {
                final submitData =
                    await showBaseModalBottomSheet<FoodSubmitData>(
                      context: context,
                      title: 'Chỉnh sửa thực phẩm',
                      icon: LucideIcons.groceries,
                      subtitle: 'Chỉnh sửa thông tin thực phẩm',
                      child: ChangeNotifierProvider.value(
                        value: vm,
                        child: FoodModal(food: food),
                      ),
                    );
                if (submitData == null || !context.mounted) return;
                final ok = await runAction(context, () async {
                  await vm.saveFood(submitData);
                  return true;
                }, success: 'Đã cập nhật công thức');

                if (ok == true) {
                  vm.load();
                }
              },
              icon: Icon(
                LucideIcons.squarePen,
                size: 24,
                color: AppThemeColors.success.resolve(context),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () async {
                if (await confirmDialog(
                      context: context,
                      icon: LucideIcons.trash2,
                      title: 'Xóa thực phẩm',
                      message:
                          'Xóa "${food.name}" sẽ xóa luôn mục tủ lạnh, nhiệm vụ mua, kế hoạch và công thức liên quan.',
                    ) &&
                    context.mounted) {
                  await runAction(
                    context,
                    () => vm.deleteFood(food),
                    success: 'Đã xóa ${food.name}',
                  );
                }
              },
              icon: Icon(
                LucideIcons.trash2,
                size: 24,
                color: AppThemeColors.danger.resolve(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
