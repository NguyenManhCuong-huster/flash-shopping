import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/buttons/custom_switch.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/widgets_common.dart';
import '../auth/session_service.dart';
import '../diet/diet.dart';
import '../diet/diet_service.dart';
import 'recipe.dart';
import 'recipe_detail_page.dart';
import 'recipe_service.dart';
import 'recipe_view_model.dart';

Color _verdictColor(DietVerdict v) => switch (v) {
  DietVerdict.ok => AppColor.success,
  DietVerdict.limit => AppColor.warning,
  DietVerdict.avoid => AppColor.danger,
};

class RecipeSuggestionsPage extends StatelessWidget {
  const RecipeSuggestionsPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => RecipeSuggestionsViewModel(
      c.read<RecipeService>(),
      c.read<DietService>(),
      hasFamilyGroup: c.read<SessionService>().hasFamilyGroup,
    )..load(),
    child: const _RecipeSuggestionsView(),
  );
}

class _RecipeSuggestionsView extends StatefulWidget {
  const _RecipeSuggestionsView();

  @override
  State<_RecipeSuggestionsView> createState() => _RecipeSuggestionsViewState();
}

class _RecipeSuggestionsViewState extends State<_RecipeSuggestionsView> {
  String _selectedTab = 'fridge';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeSuggestionsViewModel>();
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              _buildTabBar(context),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _selectedTab == 'fridge'
                      ? _buildFridgeTab(vm)
                      : _buildDietTab(vm),
                ),
              ),
            ],
          ),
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
            onTap: () => Navigator.pop(context),
          ),
          Text(
            'Gợi ý món ăn',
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

  Widget _buildTabBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: FilterItem(
              label: 'Theo tủ lạnh',
              isSelected: _selectedTab == 'fridge',
              onSelected: () => setState(() => _selectedTab = 'fridge'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: 'Theo chế độ ăn',
              isSelected: _selectedTab == 'diet',
              onSelected: () => setState(() => _selectedTab = 'diet'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFridgeTab(RecipeSuggestionsViewModel vm) {
    final recipes = vm.recipes;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: CustomSwitch(
              title: 'Hiển thị công thức đủ nguyên liệu',
              value: vm.onlyCookable,
              onChanged: (_) => vm.toggle(),
            ),
          ),
          const SizedBox(height: 16),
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
      onTap: () =>
          pushPage(context, RecipeDetailPage(recipeId: recipe.recipe.id)),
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
              children: [
                Expanded(
                  child: Text(
                    recipe.recipe.name,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                recipe.canCook
                    ? BadgeWidget(
                        label: 'Nấu được ngay',
                        badgeColor: AppThemeColors.emeraldCard.resolve(context),
                        labelColor: AppThemeColors.emeraldBadgeLabel.resolve(
                          context,
                        ),
                      )
                    : BadgeWidget(
                        label: 'Có ${recipe.available}/${recipe.total}',
                        badgeColor: AppThemeColors.amberBadge.resolve(context),
                        labelColor: AppThemeColors.amberBadgeLabel.resolve(
                          context,
                        ),
                      ),
              ],
            ),
            if (expiringIngredients.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Dùng đồ sắp hết hạn: ${expiringIngredients.join(', ')}',
                style: const TextStyle(
                  color: AppColor.amber600,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
            if (missingIngredients.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Còn thiếu: ${missingIngredients.map((m) => m.foodName).join(', ')}',
                style: TextStyle(
                  color: AppThemeColors.mutedText.resolve(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDietTab(RecipeSuggestionsViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDietFilter(vm),
        const SizedBox(height: 16),
        _buildRecipeSuggestionsByDietSection(vm, vm.dietRecipes),
      ],
    );
  }

  Widget _buildDietFilter(RecipeSuggestionsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Lọc theo chế độ ăn'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: vm.dietTypes.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có danh mục chế độ ăn.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: vm.dietTypes
                      .map(
                        (dietType) => GestureDetector(
                          onTap: () => vm.toggleDiet(dietType.code),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: vm.selectedDiets.contains(dietType.code)
                                  ? AppThemeColors.emeraldCard.resolve(context)
                                  : AppThemeColors.slateCard.resolve(context),
                              border: Border.all(
                                color: vm.selectedDiets.contains(dietType.code)
                                    ? AppThemeColors.emeraldBorder.resolve(
                                        context,
                                      )
                                    : AppThemeColors.slateBorder.resolve(
                                        context,
                                      ),
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (vm.selectedDiets.contains(
                                  dietType.code,
                                )) ...[
                                  Icon(
                                    Icons.check,
                                    size: 12,
                                    color: AppThemeColors.primary.resolve(
                                      context,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  dietType.name,
                                  style: TextStyle(
                                    color:
                                        vm.selectedDiets.contains(dietType.code)
                                        ? AppThemeColors.primary.resolve(
                                            context,
                                          )
                                        : AppThemeColors.mutedText.resolve(
                                            context,
                                          ),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                if (vm.selectedDiets.length > 1) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Chú thích: món được đánh giá theo luật chặt nhất.',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: CustomSwitch(
              title: 'Hiển thị công thức phù hợp',
              value: vm.hideIncompatible,
              onChanged: (_) => vm.toggleHideIncompatible(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeSuggestionsByDietSection(
    RecipeSuggestionsViewModel vm,
    List<DietRecipeEvaluation> recipes,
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
            loading: vm.evaluating,
            error: vm.evaluateError,
            isEmpty: recipes.isEmpty,
            onRetry: vm.retryEvaluate,
            emptyText:
                'Chưa có công thức phù hợp. Hãy thêm công thức hoặc điều chỉnh bộ lọc.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: recipes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    return _buildDietRecipeCard(context, recipe, vm.dietNameOf);
                  },
                ),
                if (vm.evaluation != null &&
                    vm.evaluation!.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    vm.evaluation!.note,
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDietRecipeCard(
    BuildContext context,
    DietRecipeEvaluation dietRecipe,
    String Function(String) nameOf,
  ) {
    final problems = dietRecipe.byProfile
        .where((p) => p.verdict != DietVerdict.ok)
        .toList();
    return GestureDetector(
      onTap: () =>
          pushPage(context, RecipeDetailPage(recipeId: dietRecipe.recipeId)),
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
              children: [
                Expanded(
                  child: Text(
                    dietRecipe.recipeName,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                BadgeWidget(
                  label: dietRecipe.verdict.label,
                  badgeColor: dietRecipe.verdict.badgeColor.resolve(context),
                  labelColor: dietRecipe.verdict.color.resolve(context),
                ),
              ],
            ),
            for (final problem in problems)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${nameOf(problem.code)}: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _verdictColor(problem.verdict),
                        ),
                      ),
                      TextSpan(
                        text: problem.issues.map((i) => i.text).join('; '),
                      ),
                    ],
                  ),
                ),
              ),
            if (dietRecipe.prefers.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.thumbsUp,
                    size: 16,
                    color: AppThemeColors.success.resolve(context),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dietRecipe.prefers.join(', '),
                      style: TextStyle(
                        color: AppThemeColors.success.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Row(
                children: [
                  Icon(
                    LucideIcons.refrigerator,
                    size: 16,
                    color: AppThemeColors.mutedText.resolve(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Có ${dietRecipe.available}/${dietRecipe.total} nguyên liệu${dietRecipe.canCook ? ' · nấu được ngay' : ''}',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
