import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/mock_data.dart';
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
  String _query = '';
  List<Recipe> _filteredRecipes(List<Recipe> recipes) {
    final lowerQuery = _query.toLowerCase();
    return recipes.where((recipe) {
      final matchesQuery =
          lowerQuery.isEmpty ||
          recipe.name.toLowerCase().contains(lowerQuery) ||
          recipe.description.toLowerCase().contains(lowerQuery);
      return matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipesViewModel>();
    final filteredRecipes = _filteredRecipes(MockData.recipes);
    return Scaffold(
      backgroundColor: AppColor.emerald50,
      floatingActionButton: GestureDetector(
        onTap: () async {
          if (await pushPage<bool>(context, const RecipeFormPage()) == true)
            vm.load();
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: AppColor.gray400.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            LucideIcons.filePlusCorner,
            color: AppColor.white,
            size: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 92),
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              _buildSearchField(),
              const SizedBox(height: 16),
              _buildRecipesSection(vm, filteredRecipes),
            ],
          ),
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
          const Text(
            'Công thức nấu ăn',
            style: TextStyle(
              color: AppColor.gray800,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),

          IconButtonWidget(
            icon: LucideIcons.sparkles,
            onTap: () => pushPage(context, const SuggestionsPage()),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(8),
          hintText: 'Tìm danh sách mua sắm...',
          hintStyle: const TextStyle(
            color: AppColor.gray400,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(
            LucideIcons.search,
            color: AppColor.gray600,
            size: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColor.gray200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColor.primary),
          ),
          filled: true,
          fillColor: AppColor.white,
        ),
        style: const TextStyle(
          color: AppColor.gray800,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        onChanged: (query) => setState(() {
          _query = query;
        }),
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
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.gray200),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray400.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recipe.name,
            style: const TextStyle(
              color: AppColor.gray800,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            recipe.description,
            style: const TextStyle(
              color: AppColor.gray600,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),

          OutlineButton(
            onPressed: () async {
              final needRefresh = await pushPage<bool>(context, RecipeDetailPage(recipe: recipe));
              if (needRefresh == true) {
                context.read<RecipesViewModel>().load();
              }
            },
            backgroundColor: AppColor.amber50,
            label: 'Xem chi tiết',
            labelColor: AppColor.amber500,
          ),
        ],
      ),
    );
  }
}
