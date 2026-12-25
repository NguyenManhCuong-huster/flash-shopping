import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/widgets_common.dart';
import '../foodStorage/food_storage_page.dart';
import 'fridge_item.dart';
import 'fridge_item_detail_page.dart';
import 'fridge_item_service.dart';
import 'fridge_item_view_model.dart';

class FridgePage extends StatelessWidget {
  const FridgePage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => FridgeItemsViewModel(c.read<FridgeItemService>())..load(),
    child: const _FridgeView(),
  );
}

class _FridgeView extends StatefulWidget {
  const _FridgeView();
  @override
  State<_FridgeView> createState() => _FridgeViewState();
}

class _FridgeViewState extends State<_FridgeView> {
  Timer? _debounceSearch;
  @override
  void dispose() {
    _debounceSearch?.cancel();
    super.dispose();
  }

  String _filterLocation = 'all';
  List<FridgeItem> _filterItems(List<FridgeItem> fridgeItems) {
    return fridgeItems.where((item) {
      final matchesFilter = switch (_filterLocation) {
        'all' => true,
        'cool' => item.location == StorageLocation.cool,
        'freezer' => item.location == StorageLocation.freezer,
        'other' => item.location == StorageLocation.other,
        _ => true,
      };
      return matchesFilter;
    }).toList()..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FridgeItemsViewModel>();
    final fridgeItems = vm.fridgeItems;
    final filteredFridgeItems = _filterItems(fridgeItems);
    final fridgeItemsExpiringSoonCount = filteredFridgeItems
        .where((item) => item.daysLeft <= 3 && item.daysLeft >= 0)
        .toList()
        .length;
    final fridgeItemsExpiredCount = filteredFridgeItems
        .where((item) => item.daysLeft < 0)
        .toList()
        .length;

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
                  padding: const EdgeInsets.only(bottom: 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchField(vm),
                      const SizedBox(height: 8),
                      _buildFilterBar(vm),
                      const SizedBox(height: 16),
                      _buildStatsCardSection(
                        fridgeItemsExpiringSoonCount,
                        fridgeItemsExpiredCount,
                      ),
                      const SizedBox(height: 16),
                      _buildFridgeItemsSection(vm, filteredFridgeItems),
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

  Widget _buildHeader(FridgeItemsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Quản lý tủ lạnh',
            style: TextStyle(
              color: AppThemeColors.title.resolve(context),
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.package,
            onTap: () async {
              await pushPage(context, const FoodStoragePage());
              if (!mounted) return;
              await vm.load();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(FridgeItemsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(12),
          hintText: 'Tìm đồ trong tủ lạnh...',
          hintStyle: TextStyle(
            color: AppThemeColors.mutedText.resolve(context),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            LucideIcons.search,
            size: 16,
            color: AppThemeColors.mutedText.resolve(context),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(
              color: AppThemeColors.slateBorder.resolve(context),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(
              color: AppThemeColors.primary.resolve(context),
            ),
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

  Widget _buildFilterBar(FridgeItemsViewModel vm) {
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
              label: 'Tất cả',
              isSelected: _filterLocation == 'all',
              onSelected: () {
                setState(() => _filterLocation = 'all');
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: StorageLocation.cool.label,
              isSelected: _filterLocation == 'cool',
              onSelected: () {
                setState(() => _filterLocation = 'cool');
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: StorageLocation.freezer.label,
              isSelected: _filterLocation == 'freezer',
              onSelected: () => setState(() => _filterLocation = 'freezer'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: StorageLocation.other.label,
              isSelected: _filterLocation == 'other',
              onSelected: () => setState(() => _filterLocation = 'other'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCardSection(
    int fridgeItemsExpiringSoonCount,
    int fridgeItemsExpiredCount,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              icon: LucideIcons.calendarClock,
              value: '$fridgeItemsExpiringSoonCount món',
              title: 'Sắp hết hạn',
              color: AppThemeColors.secondary.resolve(context),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: StatCard(
              icon: LucideIcons.calendarX2,
              value: '$fridgeItemsExpiredCount món',
              title: 'Đã hết hạn',
              color: AppThemeColors.danger.resolve(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFridgeItemsSection(
    FridgeItemsViewModel vm,
    List<FridgeItem> fridgeItems,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SectionTitle(
            'Danh sách thực phẩm',
            subtitle: '${fridgeItems.length} món',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: fridgeItems.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có thực phẩm nào trong tủ lạnh.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: fridgeItems.length,
              itemBuilder: (context, index) {
                final fridgeItem = fridgeItems[index];
                return _buildFridgeItemCard(vm, fridgeItem);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFridgeItemCard(FridgeItemsViewModel vm, FridgeItem fridgeItem) {
    final int activeCount = switch (fridgeItem.status) {
      FridgeItemStatus.expired => 1,
      FridgeItemStatus.expiring => 2,
      FridgeItemStatus.fresh => 3,
      FridgeItemStatus.unknown => 4,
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
                      fridgeItem.food.name,
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (fridgeItem.note != null &&
                        fridgeItem.note!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        fridgeItem.note!,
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
              IconButton(
                onPressed: () async {
                  await pushPage(
                    context,
                    FridgeItemDetailPage(fridgeItemId: fridgeItem.id),
                  );
                  if (mounted) {
                    vm.refresh();
                  }
                },
                icon: Icon(
                  LucideIcons.chevronRight,
                  size: 24,
                  color: AppThemeColors.mutedBackground.resolve(context),
                ),
              ),
            ],
          ),
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vị trí bảo quản',
                style: TextStyle(
                  color: AppThemeColors.mutedText.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              BadgeWidget(
                icon: fridgeItem.location.icon,
                label: fridgeItem.location.label,
                badgeColor: fridgeItem.location.badgeColor.resolve(context),
                labelColor: fridgeItem.location.color.resolve(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Định lượng',
            value: '${fridgeItem.quantity} ${fridgeItem.food.unit.name}',
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Ngày mua',
            value: fridgeItem.purchasedAt != null
                ? FormatUtils.formatDate(fridgeItem.purchasedAt!)
                : 'Không xác định',
          ),
          const SizedBox(height: 12),
          Column(
            children: [
              InfoRow(
                label: 'Hạn sử dụng',
                value: '${fridgeItem.daysLeft} ngày',
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(3, (index) {
                  final bool isActive = index < activeCount;
                  return Expanded(
                    child: Container(
                      height: 6,
                      margin: EdgeInsets.only(right: index < 2 ? 12.0 : 0.0),
                      decoration: BoxDecoration(
                        color: isActive
                            ? fridgeItem.status.color.resolve(context)
                            : AppThemeColors.slateBadge.resolve(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
