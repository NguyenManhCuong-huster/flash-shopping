import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/buttons/custom_switch.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/widgets_common.dart';
import 'recipe.dart';
import 'recipe_detail_page.dart';
import 'recipe_service.dart';
import 'recipe_view_model.dart';

class RecipeSuggestionsPage extends StatelessWidget {
  const RecipeSuggestionsPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => RecipeSuggestionsViewModel(c.read<RecipeService>())..load(),
    child: const _RecipeSuggestionsView(),
  );
}

class _RecipeSuggestionsView extends StatelessWidget {
  const _RecipeSuggestionsView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeSuggestionsViewModel>();
    final recipes = vm.recipes;
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, vm),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildToggleSection(context, vm),
                    const SizedBox(height: 16),
                    _buildRecipeSuggestionsSection(vm, recipes),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, RecipeSuggestionsViewModel vm) {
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
            'Gợi ý công thức',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),

          IconButtonWidget(
            icon: LucideIcons.sparkles,
            onTap: () => pushPage(context, const RecipeSuggestionsPage()),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSection(BuildContext context, RecipeSuggestionsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomSwitch(
            title: 'Chỉ hiển thị công thức có thể nấu',
            value: vm.onlyCookable,
            onChanged: (value) {
              vm.toggle();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeSuggestionsSection(
    RecipeSuggestionsViewModel vm,
    List<RecipeSuggestion> recipes,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SectionTitle(
            'Danh sách công thức',
            subtitle: '${recipes.length} công thức',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: recipes.isEmpty,
            onRetry: vm.load,
            emptyText: vm.onlyCookable
                ? 'Chưa có món nào đủ nguyên liệu.'
                : 'Hãy thêm công thức để nhận gợi ý.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return _buildRecipeCard(context, recipe);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCard(BuildContext context, RecipeSuggestion recipe) {
    final expiringIngredients = recipe.expiring;
    final missingIngredients = recipe.missing;
    return GestureDetector(
      onTap: () => pushPage(context, RecipeDetailPage(recipe: recipe.recipe)),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColor.white,
          border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    recipe.recipe.name,
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                recipe.canCook
                    ? const BadgeWidget(
                        label: 'Nấu được ngay',
                        badgeColor: AppColor.success,
                        labelColor: AppColor.white,
                      )
                    : BadgeWidget(
                        label: 'Có ${recipe.available}/${recipe.total}',
                        badgeColor: AppColor.warning,
                        labelColor: AppColor.white,
                      ),
              ],
            ),
            if (expiringIngredients.isNotEmpty)
              Text(
                'Dùng đồ sắp hết hạn: ${expiringIngredients.join(', ')}',
                style: const TextStyle(
                  color: AppColor.amber600,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            if (missingIngredients.isNotEmpty)
              Text(
                'Còn thiếu: ${missingIngredients.map((m) => m.foodName).join(', ')}',
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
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
