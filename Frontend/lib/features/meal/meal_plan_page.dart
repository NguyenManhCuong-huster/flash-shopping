import 'package:di_cho_tien_loi/core/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import './meal_service.dart';
import '../auth/session_service.dart';
import 'meal_plan.dart';
import 'meal_plan_detail_page.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/mock_data.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import 'create_meal_plan_modal.dart';
import 'meal_plan_view_model.dart';

class MealPlanPage extends StatelessWidget {
  const MealPlanPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => MealPlanViewModel(c.read<MealService>())..load(),
    child: const _MealView(),
  );
}

class _MealView extends StatelessWidget {
  const _MealView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MealPlanViewModel>();
    final session = context.watch<SessionService>();
    // final dayPlans = vm.plansOf(vm.selectedDate);
    final mealPlans = MockData.getMealPlansByDate(
      vm.selectedDate,
    ); // Sử dụng dữ liệu giả lập
    return Scaffold(
      backgroundColor: AppColor.transparent,
      extendBody: true,
      floatingActionButton: session.isLeader
          ? GestureDetector(
              onTap: () async {
                await showBaseModalBottomSheet(
                  context: context,
                  title: 'Lên lịch bữa ăn',
                  icon: LucideIcons.calendar,
                  subtitle: FormatUtils.formatWeekdayWithDate(vm.selectedDate),
                  child: CreateMealPlanModal(date: vm.selectedDate),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 76),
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
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(context, vm, mealPlans),
              const SizedBox(height: 16),
              _buildWeeklyDateSelector(vm),
              const SizedBox(height: 16),
              _buildMealPlansSection(context, vm, mealPlans),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    MealPlanViewModel vm,
    List<MealPlan> mealPlans,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Quản lý thực đơn',
            style: TextStyle(
              color: AppColor.primary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          // if (mealPlans.isNotEmpty)
          //   IconButtonWidget(
          //     icon: LucideIcons.listTodo,
          //     onTap: mealPlans.isEmpty
          //         ? null
          //         : () => pushPage(
          //             context,
          //             IngredientsPage(day: vm.selectedDate),
          //           ),
          //   ),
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
                  style: const TextStyle(
                    color: AppColor.gray800,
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
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: vm.days.length,
              crossAxisSpacing: 8,
              mainAxisSpacing: 0,
              childAspectRatio: 0.75,
            ),
            itemCount: vm.days.length,
            itemBuilder: (context, index) {
              final day = vm.days[index];
              final isSelected = day == vm.selectedDate;
              final isToday = day == FormatUtils.dateOnly(DateTime.now());
              final hasPlan = MockData.getMealPlansByDate(day).isNotEmpty;
              // final hasPlan = vm.plansOf(day).isNotEmpty;
              return GestureDetector(
                onTap: () => vm.select(day),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.primary
                        : isToday
                        ? AppColor.emerald100
                        : AppColor.white,
                    border: Border.all(
                      color: isSelected || isToday
                          ? AppColor.primary
                          : AppColor.gray200,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        FormatUtils.formatWeekday(day),
                        style: TextStyle(
                          color: isSelected ? AppColor.white : AppColor.gray600,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          color: isSelected ? AppColor.white : AppColor.gray800,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: hasPlan
                              ? (isSelected ? AppColor.white : AppColor.primary)
                              : AppColor.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
              emptyText: 'Không có thực đơn nào được lập kế hoạch cho bữa này.',
              child: Column(
                children: mealPlans
                    .where((meal) => meal.mealPeriod == period)
                    .map(
                      (meal) => _buildMealPlanCard(
                        meal,
                        context.read<SessionService>().isLeader,
                        context,
                        vm,
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildMealPlanCard(
    MealPlan meal,
    bool isLeader,
    BuildContext context,
    MealPlanViewModel vm,
  ) {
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
          Text(
            meal.name,
            style: const TextStyle(
              color: AppColor.gray800,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 17, thickness: 1, color: AppColor.gray200),
          InfoRow(label: 'Thời gian nấu', value: '45 phút'),
          const SizedBox(height: 8),
          InfoRow(label: 'Khẩu phần', value: '4 người'),
          const SizedBox(height: 8),
          OutlineButton(
            onPressed: () async {
              await pushPage(context, MealPlanDetailPage(mealPlan: meal));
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
