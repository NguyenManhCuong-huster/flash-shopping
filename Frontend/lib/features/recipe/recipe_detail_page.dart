import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../auth/session_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/widgets_common.dart';
import 'recipe.dart';
import 'recipe_form_page.dart';
import 'recipe_view_model.dart';
import 'recipe_service.dart';

class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({super.key, required this.recipeId});
  final int recipeId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        RecipeDetailViewModel(c.read<RecipeService>(), recipeId)..load(),
    child: const _RecipeDetailView(),
  );
}

class _RecipeDetailView extends StatefulWidget {
  const _RecipeDetailView();

  @override
  State<_RecipeDetailView> createState() => _RecipeDetailViewState();
}

class _RecipeDetailViewState extends State<_RecipeDetailView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeDetailViewModel>();
    final session = context.watch<SessionService>();
    final recipe = vm.recipe;
    final canEdit =
        recipe != null && recipe.createdById == session.user?.id ||
        session.isLeader;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRecipeInfo(vm, recipe, canEdit),
                      const SizedBox(height: 16),
                      _buildIngredientsSection(vm, recipe?.ingredients),
                      const SizedBox(height: 16),
                      _buildStepsSection(vm, recipe?.steps),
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

  Widget _buildHeader(BuildContext context, RecipeDetailViewModel vm) {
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
            'Chi tiết công thức',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildRecipeInfo(
    RecipeDetailViewModel vm,
    Recipe? recipe,
    bool canEdit,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe?.name ?? 'Tên công thức chưa có',
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (recipe != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Cập nhật: ${FormatUtils.formatDateTime(recipe.updatedAt)}',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (recipe != null && canEdit) ...[
                IconButton(
                  onPressed: () async {
                    final submitData = await pushPage<RecipeSubmitData>(
                      context,
                      RecipeFormPage(recipe: recipe),
                    );
                    if (submitData == null || !context.mounted) return;
                    final ok = await runAction(context, () async {
                      await vm.updateRecipe(submitData);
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
                          title: 'Xóa công thức',
                          message: 'Xóa công thức "${recipe.name}"?',
                        ) &&
                        context.mounted) {
                      final ok = await runAction(context, () async {
                        await vm.deleteRecipe();
                        return true;
                      }, success: 'Đã xóa công thức');
                      if (ok == true && context.mounted) Navigator.pop(context);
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
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
          InfoRow(
            label: 'Người tạo',
            value: recipe?.createdByName ?? 'Chưa có thông tin',
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Thời gian nấu',
            value: '${recipe?.cookingTimeMinutes ?? 0} phút',
          ),
          const SizedBox(height: 12),
          InfoRow(label: 'Khẩu phần', value: '${recipe?.servings ?? 0} người'),
        ],
      ),
    );
  }

  Widget _buildIngredientsSection(
    RecipeDetailViewModel vm,
    List<RecipeIngredient>? ingredients,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Nguyên liệu',
            subtitle: '${ingredients?.length ?? 0} món',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: ingredients?.isEmpty ?? true,
            onRetry: vm.load,
            emptyText: 'Không có nguyên liệu nào.',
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
                children: [
                  for (int i = 0; i < (ingredients?.length ?? 0); i++) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ingredients![i].foodName ?? '',
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          FormatUtils.formatQuantityUnit(
                            ingredients[i].quantity,
                            ingredients[i].unit ?? '',
                          ),
                          style: TextStyle(
                            color: AppThemeColors.secondary.resolve(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (i < (ingredients.length) - 1)
                      Divider(
                        height: 25,
                        color: AppThemeColors.divider.resolve(context),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsSection(RecipeDetailViewModel vm, List<RecipeStep>? steps) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Các bước thực hiện',
            subtitle: '${steps?.length ?? 0} bước',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: steps?.isEmpty ?? true,
            onRetry: vm.load,
            emptyText: 'Không có công thức nào.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: steps?.length ?? 0,
              itemBuilder: (context, index) {
                final step = steps?[index];
                return _buildRecipeStepCard(step);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeStepCard(RecipeStep? step) {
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
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppThemeColors.amberBadge.resolve(context),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${step?.stepNumber ?? '0'}',
                    style: TextStyle(
                      color: AppThemeColors.amberBadgeLabel.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                step?.title ?? '',
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            step?.description ?? '',
            style: TextStyle(
              color: AppThemeColors.mutedText.resolve(context),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
