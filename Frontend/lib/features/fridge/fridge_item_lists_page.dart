import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../food/food_service.dart';
import '../auth/session_service.dart';
import '../food/food.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
<<<<<<< HEAD:Frontend/lib/features/fridge/fridge_item_lists_page.dart
import '../../core/utils/mock_data.dart';
=======
import '../../core/base_view_model.dart';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/fridge/fridge_page.dart
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/widgets_common.dart';
import 'fridge_item_detail_page.dart';
import 'fridge_view_model.dart';

class FridgePage extends StatelessWidget {
  const FridgePage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => FridgeItemsViewModel(c.read<FoodService>())..load(),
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
    final session = context.watch<SessionService>();
<<<<<<< HEAD:Frontend/lib/features/fridge/fridge_item_lists_page.dart
    final fridgeItems = vm.fridgeItems;
=======
    final fridgeItems = vm.items;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/fridge/fridge_page.dart
    final filteredFridgeItems = _filterItems(fridgeItems);
    final fridgeItemsExpiringSoonCount = filteredFridgeItems
        .where((item) => item.daysLeft <= 3)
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
<<<<<<< HEAD:Frontend/lib/features/fridge/fridge_item_lists_page.dart
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(vm),
            const SizedBox(height: 16),
            Expanded(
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
          ],
=======
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(vm),
              const SizedBox(height: 16),
              _buildSearchField(vm),
              const SizedBox(height: 8),
              _buildFilterBar(vm),
              const SizedBox(height: 16),
              _buildStatsCardSection(vm),
              const SizedBox(height: 16),
              _buildFridgeListSection(vm, filteredFridgeItems),
            ],
          ),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/fridge/fridge_page.dart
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
          IconButtonWidget(icon: LucideIcons.refreshCw, onTap: vm.load),
        ],
      ),
    );
  }

  Widget _buildSearchField(FridgeItemsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(8),
          hintText: 'Tìm đồ trong tủ lạnh...',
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
      padding: const EdgeInsets.all(4),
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
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: StorageLocation.cool.label,
              isSelected: _filterLocation == 'cool',
              onSelected: () {
                setState(() => _filterLocation = 'cool');
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: StorageLocation.freezer.label,
              isSelected: _filterLocation == 'freezer',
              onSelected: () => setState(() => _filterLocation = 'freezer'),
            ),
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD:Frontend/lib/features/fridge/fridge_item_lists_page.dart
  Widget _buildStatsCardSection(
    int fridgeItemsExpiringSoonCount,
    int fridgeItemsExpiredCount,
  ) {
=======
  Widget _buildStatsCardSection(FridgeViewModel vm) {
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/fridge/fridge_page.dart
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              icon: LucideIcons.calendarClock,
<<<<<<< HEAD:Frontend/lib/features/fridge/fridge_item_lists_page.dart
              value: '$fridgeItemsExpiringSoonCount món',
=======
              backgroundColor: AppColor.amber50,
              borderColor: AppColor.amber200,
              value: '${vm.summary.expiring} món',
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/fridge/fridge_page.dart
              title: 'Sắp hết hạn',
              subtitle: 'Cần sử dụng ngay',
              color: AppThemeColors.secondary.resolve(context),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: StatCard(
              icon: LucideIcons.calendarX2,
<<<<<<< HEAD:Frontend/lib/features/fridge/fridge_item_lists_page.dart
              value: '$fridgeItemsExpiredCount món',
=======
              backgroundColor: AppColor.red50,
              borderColor: AppColor.red200,
              value: '${vm.summary.expired} món',
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235:Frontend/lib/features/fridge/fridge_page.dart
              title: 'Đã hết hạn',
              subtitle: 'Vui lòng loại bỏ ngay',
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
                return _buildFridgeItemCard(fridgeItem);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFridgeItemCard(FridgeItem fridgeItem) {
    final int activeCount = switch (fridgeItem.status) {
      FridgeItemStatus.expired => 1,
      FridgeItemStatus.expiring => 2,
      FridgeItemStatus.fresh => 3,
    };
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.card.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fridgeItem.food.name,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 20,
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
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
              IconButton(
                onPressed: () async {
                  await pushPage(
                    context,
                    FridgeItemDetailPage(fridgeItemId: fridgeItem.id),
                  );
                  if (mounted) {
                    context.read<FridgeItemsViewModel>().load();
                  }
                },
                icon: Icon(
                  LucideIcons.ellipsisVertical,
                  size: 20,
                  color: AppThemeColors.muted.resolve(context),
                ),
              ),
              
            ],
          ),
          Divider(
            height: 17,
            color: AppThemeColors.divider.resolve(context),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vị trí bảo quản',
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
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
          const SizedBox(height: 8),
          InfoRow(
            label: 'Định lượng',
            value: '${fridgeItem.quantity} ${fridgeItem.food.unit.name}',
          ),
          const SizedBox(height: 8),
          InfoRow(
            label: 'Ngày mua',
            value: fridgeItem.purchasedAt != null
                ? FormatUtils.formatDate(fridgeItem.purchasedAt!)
                : 'Không xác định',
          ),
          const SizedBox(height: 8),
          Column(
            children: [
              InfoRow(
                label: 'Hạn sử dụng',
                value: '${fridgeItem.daysLeft} ngày',
              ),
              const SizedBox(height: 4),
              Row(
                children: List.generate(3, (index) {
                  final bool isActive = index < activeCount;
                  return Expanded(
                    child: Container(
                      height: 8,
                      margin: EdgeInsets.only(right: index < 2 ? 4.0 : 0.0),
                      decoration: BoxDecoration(
                        color: isActive
                            ? fridgeItem.status.color.resolve(context)
                            : AppThemeColors.slateBorder.resolve(context),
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
