import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'meal_service.dart';
import 'meal_plan.dart';
import 'meal_plan_view_model.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_form_page.dart';
import '../recipe/recipe_service.dart';
import '../group/group_service.dart';
import '../auth/session_service.dart';
import 'add_missing_ingredient_modal.dart';
import '../shopping/shopping_session_detail_page.dart';
import '../shopping/shopping_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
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
  final Set<int> _completedSteps = {};
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MealPlanDetailViewModel>();
    final mealPlan = vm.mealPlan;
    final recipe = vm.recipe;
    final ingredients = vm.ingredients;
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
              _buildHeader(context, vm, mealPlan, isLeader),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildMealPlanInfo(vm, mealPlan),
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

  Widget _buildMealPlanInfo(MealPlanDetailViewModel vm, MealPlan mealPlan) {
    final recipe = vm.recipe;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mealPlan.name,
                      style: TextStyle(
                        color: AppThemeColors.secondary.resolve(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Ngày tạo: ${FormatUtils.formatDate(mealPlan.plannedAt)}',
                      style: TextStyle(
                        color: AppThemeColors.mutedText.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              BadgeWidget(
                label: mealPlan.mealPeriod.label,
                badgeColor: mealPlan.mealPeriod.badgeColor.resolve(context),
                labelColor: mealPlan.mealPeriod.labelColor.resolve(context),
              ),
            ],
          ),
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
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
          InfoRow(label: 'Khẩu phần', value: '${recipe?.servings ?? 0} người'),
          if (recipe?.description != null &&
              recipe!.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppThemeColors.amberCard.resolve(context),
                border: Border.all(
                  color: AppThemeColors.amberBorder.resolve(context),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.filePenLine,
                        size: 12,
                        color: AppThemeColors.mutedText.resolve(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Mô tả công thức',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.description,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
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
          const SizedBox(width: 6),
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
              Expanded(
                child: Text(
                  ingredient.foodName,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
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
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
          InfoRow(
            label: 'Định lượng cần',
            value: FormatUtils.formatQuantityUnit(
              ingredient.requiredQuantity,
              ingredient.unit,
            ),
          ),
          const SizedBox(height: 12),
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
                  final isCompleted = _completedSteps.contains(step.stepNumber);
                  return _buildRecipeStepCard(
                    step,
                    isCompleted,
                    () => setState(() {
                      if (isCompleted) {
                        _completedSteps.remove(step.stepNumber);
                      } else {
                        _completedSteps.add(step.stepNumber);
                      }
                    }),
                  );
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

  Widget _buildRecipeStepCard(
    RecipeStep step,
    bool isCompleted,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppThemeColors.surface.resolve(context),
          border: Border.all(
            color: AppThemeColors.slateBorder.resolve(context),
          ),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BadgeWidget(
                  label: 'Bước ${step.stepNumber}',
                  badgeColor: isCompleted
                      ? AppThemeColors.slateBadge.resolve(context)
                      : AppThemeColors.amberBadge.resolve(context),
                  labelColor: isCompleted
                      ? AppThemeColors.slateBadgeLabel.resolve(context)
                      : AppThemeColors.amberBadgeLabel.resolve(context),
                ),
                Icon(
                  isCompleted ? LucideIcons.checkCircle : LucideIcons.circle,
                  color: isCompleted
                      ? AppThemeColors.primary.resolve(context)
                      : AppThemeColors.mutedBackground.resolve(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              step.title,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                decoration: isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              step.description,
              style: TextStyle(
                color: AppThemeColors.mutedText.resolve(context),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
