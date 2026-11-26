import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'meal_service.dart';
import 'meal_plan.dart';
import 'meal_plan_view_model.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_form_page.dart';
import '../recipe/recipe_service.dart';
import '../food/food.dart';
import '../group/account_service.dart';
import 'ingredients/add_missing_ingredient_modal.dart';
import '../shopping/shopping_session_detail_page.dart';
import '../shopping/shopping_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/mock_data.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/tab_bar.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/widgets_common.dart';

class MealPlanDetailPage extends StatelessWidget {
  const MealPlanDetailPage({super.key, required this.mealPlan});
  final MealPlan mealPlan;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => MealPlanDetailViewModel(
      c.read<AccountService>(),
      c.read<MealService>(),
      c.read<RecipeService>(),
      c.read<ShoppingService>(),
      mealPlan,
    )..load(),
    child: _MealPlanDetailView(mealPlan: mealPlan),
  );
}

class _MealPlanDetailView extends StatefulWidget {
  const _MealPlanDetailView({required this.mealPlan});

  final MealPlan mealPlan;
  @override
  State<_MealPlanDetailView> createState() => _MealPlanDetailViewState();
}

class _MealPlanDetailViewState extends State<_MealPlanDetailView> {
  String _selectedSection = 'ingredient';

  @override
  Widget build(BuildContext context) {
    final mealPlan = widget.mealPlan;
    final vm = context.watch<MealPlanDetailViewModel>();
    // final recipe = vm.recipe;
    // final ingredients = vm.ingredients;
    final recipe = MockData.getRecipeByMealPlanId(mealPlan.id);
    final ingredients = MockData.getMealIngredientByMealId(mealPlan.id);
    final isLeader = true; // Giả sử người dùng hiện tại là leader

    return Scaffold(
      backgroundColor: AppColor.emerald50,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildHeader(context, vm, mealPlan, true),
            const SizedBox(height: 16),
            _buildMealPlanInfo(recipe),
            const SizedBox(height: 16),
            _buildTabBar(),
            const SizedBox(height: 16),
            if (_selectedSection == 'recipe')
              _buildRecipeSection(recipe, vm)
            else
              _buildIngredientSection(vm, ingredients, isLeader),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    MealPlanDetailViewModel vm,
    MealPlan? mealPlan,
    bool isLeader,
  ) {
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
          const Text(
            'Chi tiết thực đơn',
            style: TextStyle(
              color: AppColor.gray800,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (mealPlan != null && isLeader) ...[
            IconButtonWidget(
              icon: LucideIcons.trash2,
              onTap: () async {
                if (await confirmDialog(
                      context: context,
                      icon: LucideIcons.trash2,
                      title: 'Xóa thực đơn',
                      message:
                          'Xóa thực đơn "${mealPlan.name}" cho ${mealPlan.mealPeriod.label} ngày ${FormatUtils.formatDate(mealPlan.date)}?',
                    ) &&
                    context.mounted) {
                  final ok = await runAction(context, () async {
                    await vm.delete(mealPlan.id);
                    return true;
                  }, success: 'Đã xóa công thức');
                  if (ok == true && context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMealPlanInfo(Recipe? recipe) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray400.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColor.amber100, AppColor.amber50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe?.name ?? 'Tên công thức chưa có',
                  style: const TextStyle(
                    color: AppColor.amber500,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  recipe?.description ?? 'Mô tả công thức chưa có',
                  style: const TextStyle(
                    color: AppColor.gray600,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  label: 'Người tạo',
                  value: recipe?.createdByName ?? 'Chưa có thông tin',
                ),
                const SizedBox(height: 8),
                InfoRow(label: 'Thời gian nấu', value: '45 phút'),
                const SizedBox(height: 8),
                InfoRow(label: 'Khẩu phần', value: '4 người'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.gray200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: TabBarWidget(
              label: 'Nguyên liệu',
              isSelected: _selectedSection == 'ingredient',
              onSelected: () => setState(() => _selectedSection = 'ingredient'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TabBarWidget(
              label: 'Công thức',
              isSelected: _selectedSection == 'recipe',
              onSelected: () => setState(() => _selectedSection = 'recipe'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientSection(
    MealPlanDetailViewModel vm,
    List<MealIngredient> ingredients,
    bool isLeader,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Nguyên liệu', subtitle: '${ingredients.length} món'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: ingredients.isEmpty,
            onRetry: vm.load,
            emptyText: 'Không có nguyên liệu nào cần kiểm tra.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: ingredients.length,
              itemBuilder: (context, index) {
                final ingredient = ingredients[index];
                final food = MockData.getFoodById(ingredient.foodId);
                return _buildIngredientCard(ingredient, food);
              },
            ),
          ),
          if (ingredients.any((i) => !i.enough)) ...[
            const SizedBox(height: 16),
            PrimaryButton(
              saving: false,
              onPressed: () async {
                final shoppingSessions = await vm.incompleteShoppingSessions();
                final members = await vm.groupMembers();
                final result = await showBaseModalBottomSheet(
                  context: context,
                  title: 'Tạo phiên mua sắm',
                  icon: LucideIcons.shoppingCartPlus,
                  subtitle: 'Thêm nguyên liệu còn thiếu vào phiên mua sắm',
                  child: AddMissingIngredientModal(
                    mealPlan: widget.mealPlan,
                    incompleteShoppingSessions: shoppingSessions,
                    groupMembers: members,
                    date: widget.mealPlan.date,
                    isLeader: isLeader,
                  ),
                );

                if (!context.mounted || result == null) return;

                final session = await vm.addMissingItemsToShoppingSession(
                  sessionId: result.sessionId,
                  newShoppingSessionName: result.newShoppingSessionName,
                  assignToMember: result.assignToMember,
                );

                if (session != null && context.mounted) {
                  await pushPage(
                    context,
                    ShoppingSessionDetailPage(sessionId: session.id),
                  );
                }
              },
              label: 'Tạo danh sách mua sắm',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientCard(MealIngredient ingredient, Food food) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.gray200),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray400.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                food.name,
                style: const TextStyle(
                  color: AppColor.gray800,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              BadgeWidget(
                label: ingredient.enough ? 'Có sẵn' : 'Cần mua',
                badgeColor: ingredient.enough
                    ? AppColor.emerald50
                    : AppColor.amber50,
                labelColor: ingredient.enough
                    ? AppColor.emerald500
                    : AppColor.amber500,
              ),
            ],
          ),
          const SizedBox(height: 8),
          InfoRow(
            label: 'Định lượng cần',
            value: FormatUtils.formatQuantityUnit(
              ingredient.requiredQuantity,
              food.unit.name,
            ),
          ),
          const SizedBox(height: 4),
          InfoRow(
            label: 'Định lượng có',
            value: FormatUtils.formatQuantityUnit(
              ingredient.availableQuantity,
              food.unit.name,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeSection(Recipe? recipe, MealPlanDetailViewModel vm) {
    final steps = recipe?.steps ?? [];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Công thức', subtitle: '${steps.length} bước'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: recipe == null,
            onRetry: vm.load,
            emptyText: 'Không có công thức nào.',
            child: AsyncSection(
              loading: vm.loading,
              error: vm.loadError,
              isEmpty: steps.isEmpty,
              onRetry: vm.load,
              emptyText: 'Không có bước nào để hiển thị.',
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemCount: steps.length,
                itemBuilder: (context, index) {
                  final step = steps[index];
                  return _buildRecipeStepCard(step);
                },
              ),
            ),
          ),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 16),
            PrimaryButton(
              saving: false,
              onPressed: () async {
                if (await pushPage<bool>(
                      context,
                      RecipeFormPage(recipe: recipe),
                    ) ==
                    true) {
                  vm.load();
                }
              },
              label: 'Chỉnh sửa công thức',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecipeStepCard(RecipeStep step) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.gray200),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray400.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColor.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${step.stepNumber}',
                    style: const TextStyle(
                      color: AppColor.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                step.title,
                style: const TextStyle(
                  color: AppColor.gray800,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            step.description,
            style: const TextStyle(
              color: AppColor.gray600,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
