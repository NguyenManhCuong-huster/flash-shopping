import 'package:di_cho_tien_loi/core/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import './meal_service.dart';
import 'meal_plan.dart';
import 'meal_plan_detail_page.dart';
import 'meal_plan_ingredients_page.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import 'create_meal_plan_modal.dart';
import 'meal_plan_view_model.dart';
import '../recipe/recipe_service.dart';
import '../recipe/recipe_view_model.dart';

class MealPlanListPage extends StatelessWidget {
  const MealPlanListPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        MealPlanViewModel(c.read<MealPlanService>(), c.read<RecipeService>())
          ..load(),
    child: const _MealPlanListView(),
  );
}

class _MealPlanListView extends StatefulWidget {
  const _MealPlanListView();

  @override
  State<_MealPlanListView> createState() => _MealPlanListViewState();
}

class _MealPlanListViewState extends State<_MealPlanListView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MealPlanViewModel>();
    final mealPlans = vm.plansOf(vm.selectedDate);
    return Scaffold(
      backgroundColor: AppColor.transparent,
      extendBody: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(vm),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: vm.refresh,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWeeklyDateSelector(vm),
                      const SizedBox(height: 16),
                      _buildMealPlansSection(context, vm, mealPlans),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    MealPlanViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Quản lý thực đơn',
            style: TextStyle(
              color: AppThemeColors.title.resolve(context),
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButtonWidget(
            onTap: () async {
              final submitData =
                  await showBaseModalBottomSheet<MealPlanSubmitData>(
                    context: context,
                    title: 'Lên lịch bữa ăn',
                    icon: LucideIcons.calendar,
                    subtitle: FormatUtils.formatWeekdayWithDate(
                      vm.selectedDate,
                    ),
                    isScrollable: false,
                    child: ChangeNotifierProvider(
                      create: (c) =>
                          RecipePickerViewModel(c.read<RecipeService>())
                            ..searchPicker(''),
                      child: CreateMealPlanModal(date: vm.selectedDate),
                    ),
                  );
              if (submitData == null || !context.mounted) return;

              final ok = await runAction(context, () async {
                await vm.createMealPlan(submitData);
                return true;
              }, success: 'Tạo thực đơn mới thành công.');
              if (ok == true) vm.refresh();
            },
            icon: LucideIcons.plus,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyDateSelector(MealPlanViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              IconButtonWidget(
                icon: LucideIcons.chevronLeft,
                onTap: () => vm.shiftWeek(-1),
              ),
              Expanded(
                child: Text(
                  '${FormatUtils.formatDate(vm.weekStart)} - ${FormatUtils.formatDate(vm.weekStart.add(const Duration(days: 6)))}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButtonWidget(
                icon: LucideIcons.chevronRight,
                onTap: () => vm.shiftWeek(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: vm.days.length,
              crossAxisSpacing: 8,
              mainAxisSpacing: 0,
              childAspectRatio: 0.7,
            ),
            itemCount: vm.days.length,
            itemBuilder: (context, index) {
              final day = vm.days[index];
              final isSelected = day == vm.selectedDate;
              final isToday = day == FormatUtils.dateOnly(DateTime.now());
              final hasPlan = vm.plansOf(day).isNotEmpty;
              return GestureDetector(
                onTap: () => vm.select(day),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppThemeColors.primary.resolve(context)
                        : isToday
                        ? AppThemeColors.emeraldCard.resolve(context)
                        : AppThemeColors.surface.resolve(context),
                    border: Border.all(
                      color: isSelected || isToday
                          ? AppThemeColors.emeraldBorder.resolve(context)
                          : AppThemeColors.slateBorder.resolve(context),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            FormatUtils.formatWeekday(day),
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            softWrap: false,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColor.white
                                  : AppThemeColors.mutedText.resolve(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              color: isSelected
                                  ? AppColor.white
                                  : AppThemeColors.text.resolve(context),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      if (hasPlan) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColor.white
                                : AppThemeColors.primary.resolve(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          OutlineButton(
            onPressed: () =>
                pushPage(context, MealPlanIngredientsPage(day: vm.selectedDate)),
            backgroundColor: AppThemeColors.amberCard.resolve(context),
            borderColor: AppThemeColors.amberBorder.resolve(context),
            label: 'Kiểm tra nguyên liệu',
            labelColor: AppThemeColors.secondary.resolve(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlansSection(
    BuildContext context,
    MealPlanViewModel vm,
    List<MealPlan> mealPlans,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (final period in MealPeriod.values) ...[
            SectionTitle(
              period.label,
              subtitle:
                  '${mealPlans.where((meal) => meal.mealPeriod == period).length} món',
            ),
            const SizedBox(height: 8),
            AsyncSection(
              loading: vm.loading,
              error: vm.loadError,
              isEmpty: mealPlans
                  .where((meal) => meal.mealPeriod == period)
                  .isEmpty,
              onRetry: vm.load,
              emptyText: 'Bạn chưa lập kế hoạch cho bữa này',
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemCount: mealPlans
                    .where((meal) => meal.mealPeriod == period)
                    .length,
                itemBuilder: (context, index) {
                  final meal = mealPlans
                      .where((meal) => meal.mealPeriod == period)
                      .toList()[index];
                  return _buildMealPlanCard(meal, vm);
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildMealPlanCard(MealPlan meal, MealPlanViewModel vm) {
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ngày tạo: ${FormatUtils.formatDate(meal.plannedAt)}',
                      style: TextStyle(
                        color: AppThemeColors.mutedText.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () async {
                  await pushPage(context, MealPlanDetailPage(mealPlan: meal));
                  if (context.mounted) vm.load();
                },
                icon: Icon(
                  LucideIcons.chevronRight,
                  size: 24,
                  color: AppThemeColors.mutedBackground.resolve(context),
                ),
              ),
            ],
          ),
          Divider(
            height: 25,
            color: AppThemeColors.divider.resolve(context),
          ),
          InfoRow(
            label: 'Thời gian nấu',
            value: '${meal.cookingTimeMinutes} phút',
          ),
          const SizedBox(height: 12),
          InfoRow(label: 'Khẩu phần', value: '${meal.servings} người'),
        ],
      ),
    );
  }
}
