import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'insight_service.dart';
import 'stats_view_model.dart';
import 'stock_events_page.dart';
import '../notifications/misc.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/custom_date_field.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/widgets_common.dart';

const eventLabels = {
  'purchase': 'Mua',
  'add': 'Nhập tay',
  'consume': 'Đã dùng',
  'discard': 'Bỏ đi',
  'adjust': 'Điều chỉnh',
  'remove': 'Xóa khỏi tủ',
};

/// UC10 - Thống kê mua và tiêu thụ trong khoảng thời gian.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => StatsViewModel(c.read<InsightService>())..load(),
    child: const _StatsView(),
  );
}

class _StatsView extends StatefulWidget {
  const _StatsView();

  @override
  State<_StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends State<_StatsView> with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StatsViewModel>();
    final report = vm.report;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildFilterBar(vm),
                      const SizedBox(height: 8),
                      Text(
                        '-- hoặc --',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDateRange(context, vm),
                      const SizedBox(height: 16),
                      _buildStatsCardSection(report),
                      const SizedBox(height: 16),
                      _buildCategoryStatsSection(vm, report),
                      const SizedBox(height: 16),
                      _buildFoodStatsSection(context, vm, report),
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

  Widget _buildHeader(BuildContext context, StatsViewModel vm) {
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
            'Thống kê & Báo cáo',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.rotateCcwClock,
            onTap: () =>
                pushPage(context, StockEventsPage(from: vm.from, to: vm.to)),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRange(BuildContext context, StatsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: DateField(
              label: 'Từ ngày',
              value: vm.from,
              onChanged: (d) => vm.setRange(d, vm.to),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DateField(
              label: 'Đến ngày',
              value: vm.to,
              onChanged: (d) => vm.setRange(vm.from, d),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(StatsViewModel vm) {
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
              label: '7 ngày',
              isSelected: vm.selectedRange == 7,
              onSelected: () => vm.setSelectedRange(7),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: '30 ngày',
              isSelected: vm.selectedRange == 30,
              onSelected: () => vm.setSelectedRange(30),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: '90 ngày',
              isSelected: vm.selectedRange == 90,
              onSelected: () => vm.setSelectedRange(90),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCardSection(StatsReport? report) {
    final totalShoppingItemsCount = report?.totals['shopping'];
    final totalAdd = report?.totals['add'];
    final totalConsumed = report?.totals['consume'];
    final totalDiscarded = report?.totals['discard'];
    final wasteRate = report?.totals['wasteRate'];
    final totalPurchasedItemsCount = report?.totals['purchase'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: LucideIcons.shoppingCart,
                  value: '${totalShoppingItemsCount ?? 0} món',
                  title: 'Cần mua',
                  color: AppColor.blue500,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  icon: LucideIcons.cookingPot,
                  value: '${totalAdd ?? 0} món',
                  title: 'Đã thêm',
                  color: AppColor.amber500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: LucideIcons.shoppingCart,
                  value: '${totalConsumed ?? 0} món',
                  title: 'Đã sử dụng',
                  color: AppColor.blue500,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  icon: LucideIcons.cookingPot,
                  value: '${totalDiscarded ?? 0} món',
                  title: 'Đã bỏ',
                  color: AppColor.amber500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRowStat(
            'Tỉ lệ lãng phí',
            'Số lần bỏ đi / (dùng + bỏ đi)',
            '${((wasteRate ?? 0) * 100).toStringAsFixed(1)}%',
            LucideIcons.trash2,
            AppThemeColors.redCard,
            AppThemeColors.danger,
          ),
          const SizedBox(height: 16),
          _buildRowStat(
            'Đi chợ',
            'Số lượng đã mua/tổng số cần mua',
            '${(totalPurchasedItemsCount ?? 0)} / ${(totalShoppingItemsCount ?? 1)}',
            LucideIcons.checkCircle,
            AppThemeColors.emeraldCard,
            AppThemeColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildRowStat(
    String title,
    String subtitle,
    String value,
    IconData icon,
    AppThemeColor color,
    AppThemeColor valueColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.resolve(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: valueColor.resolve(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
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
          Text(
            value,
            style: TextStyle(
              color: valueColor.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryStatsSection(StatsViewModel vm, StatsReport? report) {
    final categories = report?.byCategory ?? [];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SectionTitle('Thống kê theo danh mục'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: categories.isEmpty,
            onRetry: () => vm.load(),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppThemeColors.surface.resolve(context),
                border: Border.all(
                  color: AppThemeColors.slateBorder.resolve(context),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return buildCategoryBar(
                    context,
                    category,
                    categories
                        .map(
                          (e) => e.inEvents + e.consumeEvents + e.discardEvents,
                        )
                        .fold(0, (a, b) => a > b ? a : b),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategoryBar(
    BuildContext context,
    CategoryStat categoryStat,
    int max,
  ) {
    Widget seg(int v, Color color) => v == 0
        ? const SizedBox()
        : Expanded(
            flex: v,
            child: Container(height: 12, color: color),
          );
    final total =
        categoryStat.inEvents +
        categoryStat.consumeEvents +
        categoryStat.discardEvents;
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            categoryStat.category,
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: total == 0 ? 1 : total,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    children: [
                      seg(
                        categoryStat.inEvents,
                        AppThemeColors.primary.resolve(context),
                      ),
                      seg(
                        categoryStat.consumeEvents,
                        AppThemeColors.accent.resolve(context),
                      ),
                      seg(
                        categoryStat.discardEvents,
                        AppThemeColors.danger.resolve(context),
                      ),
                    ],
                  ),
                ),
              ),
              if (max - total > 0) ...[
                Expanded(flex: max - total, child: const SizedBox()),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$total',
          style: TextStyle(
            color: AppThemeColors.text.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.right,
        ),
      ],
    );
  }
}

Widget _buildFoodStatsSection(
  BuildContext context,
  StatsViewModel vm,
  StatsReport? report,
) {
  final foodStats = report?.byFood ?? [];
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        const SectionTitle('Thống kê theo thực phẩm'),
        const SizedBox(height: 8),
        AsyncSection(
          loading: vm.loading,
          error: vm.loadError,
          isEmpty: foodStats.isEmpty,
          onRetry: () => vm.load(),
          child: DataTable(
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            columnSpacing: 12,
            columns: [
              DataColumn(
                label: Text(
                  'Thực phẩm',
                  style: TextStyle(
                    color: AppThemeColors.secondary.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Đã mua',
                  style: TextStyle(
                    color: AppThemeColors.secondary.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                numeric: true,
              ),
              DataColumn(
                label: Text(
                  'Đã dùng',
                  style: TextStyle(
                    color: AppThemeColors.secondary.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                numeric: true,
              ),
              DataColumn(
                label: Text(
                  'Đã bỏ',
                  style: TextStyle(
                    color: AppThemeColors.secondary.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                numeric: true,
              ),
            ],
            rows: [
              for (final f in foodStats)
                DataRow(
                  cells: [
                    DataCell(
                      Text(
                        '${f.foodName} (${f.unit})',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        FormatUtils.formatQuantity(f.purchased + f.added),
                        style: TextStyle(
                          color: AppThemeColors.text.resolve(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        FormatUtils.formatQuantity(f.consumed),
                        style: TextStyle(
                          color: AppThemeColors.text.resolve(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        FormatUtils.formatQuantity(f.discarded),
                        style: TextStyle(
                          color: f.discarded > 0 ? AppThemeColors.danger.resolve(context) : null,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
