import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
<<<<<<< HEAD:Frontend/lib/features/recipe/recipe_lists_page.dart
import '../../core/utils/app_theme_colors.dart';
=======
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/recipe/recipes_lists_page.dart
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/widgets_common.dart';
import 'recipe.dart';
import 'recipe_detail_page.dart';
import 'recipe_form_page.dart';
import 'recipe_view_model.dart';
import 'recipe_service.dart';
import 'recipe_suggestions_page.dart';

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => RecipesViewModel(c.read<RecipeService>())..load(),
    child: const _RecipesView(),
  );
}

class _RecipesView extends StatefulWidget {
  const _RecipesView();
  @override
  State<_RecipesView> createState() => _RecipesViewState();
}

class _RecipesViewState extends State<_RecipesView> {
  Timer? _debounceSearch;

  @override
  void dispose() {
    _debounceSearch?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipesViewModel>();
<<<<<<< HEAD:Frontend/lib/features/recipe/recipe_lists_page.dart
    final recipes = vm.recipes;
=======
    final filteredRecipes = _filteredRecipes(vm.recipes);
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/recipe/recipes_lists_page.dart
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final submitData = await pushPage<RecipeSubmitData>(
            context,
            const RecipeFormPage(),
          );
          if (submitData == null || !context.mounted) return;

          final ok = await runAction(context, () async {
            await vm.createRecipe(submitData);
            return true;
          }, success: 'Đã tạo công thức mới');

          if (ok == true) {
            vm.load();
          }
        },
        backgroundColor: AppColor.emerald500,
        icon: const Icon(
          LucideIcons.plus,
          size: 24,
          color: AppColor.white,
        ),
        label: const Text(
          'Tạo công thức mới',
          style: TextStyle(
            color: AppColor.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, vm),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  children: [
                    _buildSearchField(vm),
                    const SizedBox(height: 16),
                    _buildRecipesSection(vm, recipes),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, RecipesViewModel vm) {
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
            'Công thức nấu ăn',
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

  Widget _buildSearchField(RecipesViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(6),
          hintText: 'Tìm công thức nấu ăn...',
          hintStyle: TextStyle(
            color: AppThemeColors.muted.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            LucideIcons.search,
            size: 16,
            color: AppThemeColors.muted.resolve(context),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppThemeColors.slateBorder.resolve(context)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppThemeColors.primary.resolve(context)),
          ),
          filled: true,
          fillColor: AppThemeColors.surface.resolve(context),
        ),
        style: TextStyle(
          color: AppThemeColors.text.resolve(context),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        onChanged: (value) {
          _debounceSearch?.cancel();
          _debounceSearch = Timer(const Duration(milliseconds: 400), () {
            vm.query = value;
            vm.load();
          });
        },
      ),
    );
  }

  Widget _buildRecipesSection(RecipesViewModel vm, List<Recipe> recipes) {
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
            emptyText:
                'Không có công thức nào được tìm thấy. Vui lòng thử lại.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return _buildRecipeCard(recipe);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCard(Recipe recipe) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recipe.name,
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            recipe.description,
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          OutlineButton(
            onPressed: () async {
              final needRefresh = await pushPage<bool>(
                context,
                RecipeDetailPage(recipe: recipe),
              );
              if (needRefresh == true) {
                context.read<RecipesViewModel>().load();
              }
            },
            backgroundColor: AppThemeColors.amberCard.resolve(context),
            borderColor: AppThemeColors.amberBorder.resolve(context),
            label: 'Xem chi tiết',
            labelColor: AppThemeColors.secondary.resolve(context),
          ),
        ],
      ),
    );
  }
}
