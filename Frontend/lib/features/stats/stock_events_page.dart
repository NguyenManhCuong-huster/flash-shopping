import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'insight_service.dart';
import 'stock_events_view_model.dart';
import '../notifications/misc.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/widgets_common.dart';

class StockEventsPage extends StatelessWidget {
  const StockEventsPage({super.key, required this.from, required this.to});
  final DateTime from;
  final DateTime to;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        StockEventsViewModel(c.read<InsightService>())
          ..load(from: from, to: to),
    child: _StockEventsView(from: from, to: to),
  );
}

class _StockEventsView extends StatefulWidget {
  final DateTime from;
  final DateTime to;
  const _StockEventsView({required this.from, required this.to});

  @override
  State<_StockEventsView> createState() => _StockEventsViewState();
}

class _StockEventsViewState extends State<_StockEventsView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StockEventsViewModel>();
    final stockEvents = vm.events;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(vm),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildFilterBar(vm, StockEventType.values),
                      const SizedBox(height: 16),
                      _buildStockEventsSection(
                        vm,
                        stockEvents,
                        widget.from,
                        widget.to,
                      ),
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

  Widget _buildHeader(StockEventsViewModel vm) {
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
            'Biến động kho',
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

  Widget _buildFilterBar(StockEventsViewModel vm, List<StockEventType> types) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 32,
      child: ListView.separated(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemCount: (types.length) + 1,
        itemBuilder: (context, index) {
          final type = index == 0 ? null : types[index - 1];
          return _buildFilterItem(type, vm);
        },
      ),
    );
  }

  Widget _buildFilterItem(StockEventType? type, StockEventsViewModel vm) {
    final isSelected = vm.type == type?.value;
    return GestureDetector(
      onTap: () => vm.setType(type?.value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.primary.resolve(context)
              : AppThemeColors.surface.resolve(context),
          border: Border.all(
            color: isSelected
                ? AppThemeColors.primary.resolve(context)
                : AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          type?.label ?? 'Tất cả',
          style: TextStyle(
            color: isSelected
                ? AppColor.white
                : AppThemeColors.mutedText.resolve(context),
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildStockEventsSection(
    StockEventsViewModel vm,
    List<StockEvent> events,
    DateTime from,
    DateTime to,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SectionTitle(
            'Danh sách biến động kho',
            subtitle: '${events.length} thực phẩm',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: events.isEmpty,
            onRetry: () => vm.load(from: from, to: to),
            emptyText:
                'Không có thực phẩm nào được tìm thấy. Vui lòng thử lại.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return _buildStockEventCard(vm, event);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockEventCard(StockEventsViewModel vm, StockEvent event) {
    final sign = switch (event.type) {
      StockEventType.purchase || StockEventType.add => '+',
      StockEventType.adjust => event.quantity >= 0 ? '+' : '',
      _ => '-',
    };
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.foodName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  event.type.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$sign${FormatUtils.formatQuantityUnit(event.quantity.abs(), event.unit)}',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
