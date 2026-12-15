import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'meal_service.dart';
import 'meal_plan.dart';
import 'meal_plan_view_model.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_form_page.dart';
import '../recipe/recipe_service.dart';
<<<<<<< HEAD
import '../group/group_service.dart';
import '../auth/session_service.dart';
=======
import '../auth/session_service.dart';
import '../group/account_service.dart';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
import 'ingredients/add_missing_ingredient_modal.dart';
import '../shopping/shopping_session_detail_page.dart';
import '../shopping/shopping_service.dart';
import '../../core/utils/app_colors.dart';
<<<<<<< HEAD
import '../../core/utils/app_theme_colors.dart';
=======
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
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
      c.read<GroupService>(),
      c.read<MealPlanService>(),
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
    final vm = context.watch<MealPlanDetailViewModel>();
<<<<<<< HEAD
    final mealPlan = vm.mealPlan;
=======
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    final recipe = vm.recipe;
    final ingredients = vm.ingredients;
    final isLeader = context.watch<SessionService>().isLeader;

    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, vm, mealPlan, isLeader),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildMealPlanInfo(recipe),
                    const SizedBox(height: 16),
                    _buildTabBar(),
                    const SizedBox(height: 16),
                    if (_selectedSection == 'recipe')
                      _buildRecipeSection(recipe, vm)
                    else
                      _buildIngredientSection(vm, ingredients, isLeader),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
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
          Text(
            'Chi tiết thực đơn',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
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
                          'Xóa thực đơn "${mealPlan.name}" cho ${mealPlan.mealPeriod.label} ngày ${FormatUtils.formatDate(mealPlan.plannedAt)}?',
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
          ] else
            const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildMealPlanInfo(Recipe? recipe) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppThemeColors.amberGradient.resolve(context),
              border: Border.fromBorderSide(
                BorderSide(
                  color: AppThemeColors.amberBorder.resolve(context),
                  width: 1,
                ),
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
                  style: TextStyle(
                    color: AppThemeColors.secondary.resolve(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  recipe?.description ?? 'Mô tả công thức chưa có',
                  style: TextStyle(
                    color: AppThemeColors.muted.resolve(context),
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
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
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
                InfoRow(
                  label: 'Thời gian nấu',
                  value: '${recipe?.cookingTimeMinutes ?? 0} phút',
                ),
                const SizedBox(height: 8),
                InfoRow(
                  label: 'Khẩu phần',
                  value: '${recipe?.servings ?? 0} người',
                ),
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
        color: AppThemeColors.surface.resolve(context),
        borderRadius: BorderRadius.circular(999),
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
          const SizedBox(width: 8),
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
        children: [
          SectionTitle('Nguyên liệu', subtitle: '${ingredients.length} món'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: ingredients.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có nguyên liệu nào.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: ingredients.length,
              itemBuilder: (context, index) {
                final ingredient = ingredients[index];
                return _buildIngredientCard(ingredient);
              },
            ),
          ),
          if (ingredients.any((i) => !i.enough) && isLeader) ...[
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
                    mealPlan: vm.mealPlan,
                    incompleteShoppingSessions: shoppingSessions,
                    groupMembers: members,
                    date: vm.mealPlan.plannedAt,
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
                if (context.mounted) vm.load();
              },
              label: 'Tạo danh sách mua sắm',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientCard(MealIngredient ingredient) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.card.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: const Offset(0, 2),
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
                ingredient.foodName,
<<<<<<< HEAD
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
=======
                style: const TextStyle(
                  color: AppColor.gray800,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              BadgeWidget(
                label: ingredient.enough ? 'Có sẵn' : 'Cần mua',
                badgeColor: ingredient.enough
                    ? AppThemeColors.emeraldBadge.resolve(context)
                    : AppThemeColors.amberBadge.resolve(context),
                labelColor: ingredient.enough
                    ? AppThemeColors.emeraldBadgeLabel.resolve(context)
                    : AppThemeColors.amberBadgeLabel.resolve(context),
              ),
            ],
          ),
          Divider(
            height: 17,
            thickness: 1,
            color: AppThemeColors.divider.resolve(context),
          ),
          InfoRow(
            label: 'Định lượng cần',
            value: FormatUtils.formatQuantityUnit(
<<<<<<< HEAD
              ingredient.requiredQuantity!,
=======
              ingredient.requiredQuantity,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
              ingredient.unit,
            ),
          ),
          const SizedBox(height: 8),
          InfoRow(
            label: 'Định lượng có',
            value: FormatUtils.formatQuantityUnit(
              ingredient.availableQuantity,
              ingredient.unit,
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
            emptyText: 'Chưa có công thức nào.',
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
                final submitData = await pushPage<RecipeSubmitData>(
                  context,
                  RecipeFormPage(recipe: recipe),
                );
                if (submitData != null && context.mounted) {
                  await runAction(context, () async {
                    await vm.updateRecipe(submitData);
                    return true;
                  }, success: 'Đã cập nhật công thức');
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
        color: AppThemeColors.card.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: const Offset(0, 2),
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
                  color: AppThemeColors.secondary.resolve(context),
                  borderRadius: BorderRadius.circular(16),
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
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            step.description,
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
