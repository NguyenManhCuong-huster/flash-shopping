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
  int _tab = 0; // 0: Theo tủ lạnh | 1: Theo chế độ ăn

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeSuggestionsViewModel>();
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildHeader(context, vm),
            const SizedBox(height: 16),
            _buildTabBar(context),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: vm.load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 32),
                  child: _tab == 0
                      ? _buildFridgeTab(context, vm)
                      : _buildDietTab(context, vm),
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
          IconButtonWidget(
            icon: LucideIcons.refreshCw,
            onTap: vm.load,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: FilterItem(
              label: 'Theo tủ lạnh',
              isSelected: _tab == 0,
              onSelected: () => setState(() => _tab = 0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: 'Theo chế độ ăn',
              isSelected: _tab == 1,
              onSelected: () => setState(() => _tab = 1),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== TAB 1: THEO TỦ LẠNH ====================

  Widget _buildFridgeTab(
    BuildContext context,
    RecipeSuggestionsViewModel vm,
  ) {
    final recipes = vm.recipes;
    return Column(
      children: [
        _buildToggleSection(context, vm),
        const SizedBox(height: 16),
        _buildRecipeSuggestionsSection(context, vm, recipes),
      ],
    );
  }

  Widget _buildToggleSection(
    BuildContext context,
    RecipeSuggestionsViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: CustomSwitch(
        title: 'Chỉ hiển thị công thức có thể nấu',
        value: vm.onlyCookable,
        onChanged: (_) => vm.toggle(),
      ),
    );
  }

  Widget _buildRecipeSuggestionsSection(
    BuildContext context,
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
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemCount: recipes.length,
              itemBuilder: (context, index) =>
                  _buildRecipeCard(context, recipes[index]),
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppThemeColors.surface.resolve(context),
          border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              blurRadius: 2,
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
            if (expiringIngredients.isNotEmpty) ...[
              const SizedBox(height: 4),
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
              const SizedBox(height: 4),
              Text(
                'Còn thiếu: ${missingIngredients.map((m) => m.foodName).join(', ')}',
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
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

  // ==================== TAB 2: THEO CHẾ ĐỘ ĂN ====================

  Widget _buildDietTab(BuildContext context, RecipeSuggestionsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Chọn chế độ ăn để lọc'),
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
                  runSpacing: 4,
                  children: vm.dietTypes
                      .map(
                        (p) => FilterChip(
                          label: Text(p.name),
                          selected: vm.selectedDiets.contains(p.code),
                          onSelected: (_) => vm.toggleDiet(p.code),
                        ),
                      )
                      .toList(),
                ),
                if (vm.selectedDiets.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Nấu chung cho nhiều chế độ ăn: món được đánh giá theo luật chặt nhất.',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 13,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppThemeColors.surface.resolve(context),
                    border: Border.all(
                      color: AppThemeColors.slateBorder.resolve(context),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: CustomSwitch(
                    title: 'Ẩn món không phù hợp',
                    value: vm.hideIncompatible,
                    onChanged: (_) => vm.toggleHideIncompatible(),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDietResults(context, vm),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDietResults(
    BuildContext context,
    RecipeSuggestionsViewModel vm,
  ) {
    if (vm.selectedDiets.isEmpty) {
      return Text(
        'Chọn ít nhất một chế độ ăn để xem món phù hợp.',
        style: TextStyle(color: AppThemeColors.muted.resolve(context)),
      );
    }

    return AsyncSection(
      loading: vm.evaluating,
      error: vm.evaluateError,
      isEmpty: vm.dietRecipes.isEmpty,
      onRetry: vm.retryEvaluate,
      emptyText:
          'Chưa có công thức phù hợp. Hãy thêm công thức hoặc điều chỉnh bộ lọc.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Đánh giá công thức',
            subtitle: '${vm.dietRecipes.length} công thức',
          ),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: vm.dietRecipes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _buildDietRecipeCard(
              context,
              vm.dietRecipes[i],
              vm.dietNameOf,
            ),
          ),
          if (vm.evaluation != null && vm.evaluation!.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                vm.evaluation!.note,
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDietRecipeCard(
    BuildContext context,
    DietRecipeEvaluation r,
    String Function(String) nameOf,
  ) {
    final problems =
        r.byProfile.where((p) => p.verdict != DietVerdict.ok).toList();
    return GestureDetector(
      onTap: () => pushPage(
        context,
        RecipeDetailPage(
          recipe: Recipe(
            id: r.recipeId,
            name: r.recipeName,
            description: r.recipeDescription,
            createdById: 0,
            createdByName: '',
            ingredients: const [],
            steps: const [],
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppThemeColors.surface.resolve(context),
          border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              blurRadius: 2,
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
                    r.recipeName,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                BadgeWidget(
                  label: r.verdict.label,
                  badgeColor: _verdictColor(r.verdict),
                  labelColor: AppColor.white,
                ),
              ],
            ),
            for (final p in problems)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${nameOf(p.code)}: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _verdictColor(p.verdict),
                        ),
                      ),
                      TextSpan(text: p.issues.map((i) => i.text).join('; ')),
                    ],
                  ),
                ),
              ),
            if (r.prefers.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      LucideIcons.thumbsUp,
                      size: 16,
                      color: AppColor.success,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        r.prefers.join(', '),
                        style: const TextStyle(color: AppColor.success),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.refrigerator,
                    size: 16,
                    color: AppThemeColors.muted.resolve(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Có ${r.available}/${r.total} nguyên liệu${r.canCook ? ' · nấu được ngay' : ''}',
                    style: TextStyle(
                      color: AppThemeColors.muted.resolve(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
