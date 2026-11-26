import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../auth/session_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/utils/format.dart';
import '../../core/utils/mock_data.dart';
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
    // final r = vm.recipe;
    final recipe = MockData.recipes.firstWhere((r) => r.id == vm.recipe.id, orElse: () => vm.recipe);
    // Người tạo hoặc trưởng nhóm được sửa/xóa (backend kiểm tra lại)
    final canEdit = recipe.createdById == session.user?.id || session.isLeader;
    return Scaffold(
      backgroundColor: AppColor.emerald50,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(context, vm, recipe),
              const SizedBox(height: 16),
              _buildRecipeInfo(vm, recipe, canEdit),
              const SizedBox(height: 16),
              _buildIngredientsSection(vm, recipe.ingredients),
              const SizedBox(height: 16),
              _buildStepsSection(vm, recipe.steps),
            ],
          ),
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
          const Text(
            'Chi tiết công thức',
            style: TextStyle(
              color: AppColor.gray800,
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
                InfoRow(label: 'Thời gian nấu', value: '${recipe?.cookingTimeMinutes ?? 0} phút'),
                const SizedBox(height: 8),
                InfoRow(label: 'Khẩu phần', value: '${recipe?.servings ?? 0} người'),
                if (canEdit) ...[
                  const Divider(
                    height: 17,
                    thickness: 1,
                    color: AppColor.gray200,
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
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColor.white,
                border: Border.all(color: AppColor.gray200),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.gray400.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                separatorBuilder: (context, index) => const Divider(
                  height: 17,
                  thickness: 1,
                  color: AppColor.gray200,
                ),
                itemCount: ingredients.length,
                itemBuilder: (context, index) {
                  final ingredient = ingredients[index];
                  final food = MockData.getFoodById(ingredient.foodId);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        food.name,
                        style: const TextStyle(
                          color: AppColor.gray800,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        FormatUtils.formatQuantityUnit(
                          ingredient.quantity,
                          food.unit.name,
                        ),
                        style: const TextStyle(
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
