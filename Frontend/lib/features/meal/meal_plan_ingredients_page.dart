import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'meal_plan.dart';
import 'meal_service.dart';
import '../auth/session_service.dart';
import '../group/group_service.dart';
import '../shopping/shopping_service.dart';
import '../shopping/shopping_session_detail_page.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/widgets_common.dart';
import 'add_missing_ingredient_modal.dart';
import 'meal_plan_view_model.dart';

class MealPlanIngredientsPage extends StatelessWidget {
  const MealPlanIngredientsPage({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => IngredientsViewModel(
      c.read<GroupService>(),
      c.read<MealPlanService>(),
      c.read<ShoppingService>(),
      day: day,
    )..load(),
    child: const _IngredientView(),
  );
}

class _IngredientView extends StatefulWidget {
  const _IngredientView();

  @override
  State<_IngredientView> createState() => _IngredientViewState();
}

class _IngredientViewState extends State<_IngredientView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<IngredientsViewModel>();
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
              _buildHeader(vm, isLeader),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildIngredientsSection(ingredients, vm),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(IngredientsViewModel vm, bool isLeader) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Nguyên liệu trong ngày',
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  FormatUtils.formatWeekdayWithDate(vm.day),
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (isLeader && vm.ingredients.isNotEmpty)
            IconButtonWidget(
              icon: LucideIcons.shoppingCart,
              onTap: () async {
                final shoppingSessions = await runAction(
                  context,
                  vm.incompleteShoppingSessions,
                );
                if (shoppingSessions == null || !context.mounted) return;

                final members = await runAction(context, vm.groupMembers);
                if (members == null || !context.mounted) return;

                final result =
                    await showBaseModalBottomSheet<AddMissingSubmitData>(
                      context: context,
                      title: 'Tạo phiên mua sắm',
                      icon: LucideIcons.shoppingCartPlus,
                      subtitle: 'Thêm nguyên liệu còn thiếu của ngày đã chọn',
                      child: AddMissingIngredientModal(
                        incompleteShoppingSessions: shoppingSessions,
                        groupMembers: members,
                        date: vm.day,
                        isLeader: context.read<SessionService>().isLeader,
                      ),
                    );
                if (result == null || !context.mounted) return;

                final session = await runAction(
                  context,
                  () => vm.addMissingItemsToShoppingSession(
                    sessionId: result.sessionId,
                    newShoppingSessionName: result.newShoppingSessionName,
                    assignToMember: result.assignToMember,
                  ),
                  success: 'Đã thêm nguyên liệu còn thiếu vào danh sách mua',
                );
                if (session != null && context.mounted) {
                  await pushPage(
                    context,
                    ShoppingSessionDetailPage(sessionId: session.id),
                  );
                }
                if (context.mounted) await vm.load();
              },
            )
          else
            const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildIngredientsSection(
    List<MealIngredient> ingredients,
    IngredientsViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Danh sách nguyên liệu',
            subtitle: '${ingredients.length} món',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: ingredients.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có thực đơn hoặc nguyên liệu nào',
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  ingredient.foodName,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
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
          Divider(color: AppThemeColors.divider.resolve(context)),
          InfoRow(
            label: 'Định lượng cần',
            value: FormatUtils.formatQuantityUnit(
              ingredient.requiredQuantity,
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
          if (!ingredient.enough) ...[
            const SizedBox(height: 8),
            InfoRow(
              label: 'Còn thiếu',
              value: FormatUtils.formatQuantityUnit(
                ingredient.missingQuantity,
                ingredient.unit,
              ),
            ),
          ],
          if (ingredient.expiringSoon) ...[
            const SizedBox(height: 8),
            Text(
              'Nguyên liệu có sẵn sắp hết hạn.',
              style: TextStyle(color: AppColor.warning, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _addMissing(
    BuildContext context,
    IngredientsViewModel vm,
  ) async {
    final shoppingSessions = await runAction(
      context,
      vm.incompleteShoppingSessions,
    );
    if (shoppingSessions == null || !context.mounted) return;

    final members = await runAction(context, vm.groupMembers);
    if (members == null || !context.mounted) return;

    final result = await showBaseModalBottomSheet<AddMissingSubmitData>(
      context: context,
      title: 'Tạo phiên mua sắm',
      icon: LucideIcons.shoppingCartPlus,
      subtitle: 'Thêm nguyên liệu còn thiếu của ngày đã chọn',
      child: AddMissingIngredientModal(
        incompleteShoppingSessions: shoppingSessions,
        groupMembers: members,
        date: vm.day,
        isLeader: context.read<SessionService>().isLeader,
      ),
    );
    if (result == null || !context.mounted) return;

    final session = await runAction(
      context,
      () => vm.addMissingItemsToShoppingSession(
        sessionId: result.sessionId,
        newShoppingSessionName: result.newShoppingSessionName,
        assignToMember: result.assignToMember,
      ),
      success: 'Đã thêm nguyên liệu còn thiếu vào danh sách mua',
    );
    if (session != null && context.mounted) {
      await pushPage(context, ShoppingSessionDetailPage(sessionId: session.id));
    }
    if (context.mounted) await vm.load();
  }
}
