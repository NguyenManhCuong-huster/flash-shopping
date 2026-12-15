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
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/widgets_common.dart';
import 'recipe.dart';
import 'recipe_form_page.dart';
import 'recipe_view_model.dart';
import 'recipe_service.dart';

class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => RecipeDetailViewModel(c.read<RecipeService>(), recipe)..load(),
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
    // Người tạo hoặc trưởng nhóm được sửa/xóa (backend kiểm tra lại)
    final canEdit = recipe.createdById == session.user?.id || session.isLeader;
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, vm, recipe),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRecipeInfo(vm, recipe, canEdit),
                    const SizedBox(height: 16),
                    _buildIngredientsSection(vm, recipe.ingredients),
                    const SizedBox(height: 16),
                    _buildStepsSection(vm, recipe.steps),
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
    RecipeDetailViewModel vm,
    Recipe recipe,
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
            'Chi tiết công thức',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.trash2,
            onTap: () async {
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
          ),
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
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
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
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: AppThemeColors.amberGradient.resolve(context),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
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
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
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
                InfoRow(label: 'Thời gian nấu', value: '${recipe?.cookingTimeMinutes ?? 0} phút'),
                const SizedBox(height: 8),
                InfoRow(label: 'Khẩu phần', value: '${recipe?.servings ?? 0} người'),
                if (canEdit) ...[
                  Divider(
                    height: 17,
                    thickness: 1,
                    color: AppThemeColors.divider.resolve(context),
                  ),
                  PrimaryButton(
                    saving: vm.saving,
                    onPressed: () async {
                      final submitData =
                          await pushPage<RecipeSubmitData>(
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
                    label: 'Chỉnh sửa công thức',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsSection(
    RecipeDetailViewModel vm,
    List<RecipeIngredient> ingredients,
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
            emptyText: 'Không có nguyên liệu nào.',
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColor.white,
                border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppThemeColors.shadow.resolve(context),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                separatorBuilder: (context, index) => Divider(
                  height: 17,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                itemCount: ingredients.length,
                itemBuilder: (context, index) {
                  final ingredient = ingredients[index];
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ingredient.foodName ?? '',
<<<<<<< HEAD
                        style: TextStyle(
                          color: AppThemeColors.text.resolve(context),
=======
                        style: const TextStyle(
                          color: AppColor.gray800,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        FormatUtils.formatQuantityUnit(
                          ingredient.quantity,
                          ingredient.unit ?? '',
                        ),
                        style: TextStyle(
                          color: AppColor.emerald500,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
  

  Widget _buildStepsSection(RecipeDetailViewModel vm, List<RecipeStep> steps) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Các bước thực hiện', subtitle: '${steps.length} bước'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: steps.isEmpty,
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
        ],
      ),
    );
  }

  Widget _buildRecipeStepCard(RecipeStep step) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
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
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${step.stepNumber}',
                    style: const TextStyle(
                      color: AppColor.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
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
