import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../auth/session_service.dart';
import '../group/group_service.dart';
import './shopping_service.dart';
import './shopping.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/custom_switch.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/widgets_common.dart';
import 'shopping_session_detail_page.dart';
import 'shopping_session_modal.dart';
import 'shopping_session_view_model.dart';

class ShoppingSessionListPage extends StatelessWidget {
  const ShoppingSessionListPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => ShoppingSessionViewModel(
      c.read<ShoppingService>(),
      c.read<GroupService>(),
    )..load(),
    child: const _ShoppingSessionView(),
  );
}

class _ShoppingSessionView extends StatefulWidget {
  const _ShoppingSessionView();

  @override
  State<_ShoppingSessionView> createState() => _ShoppingSessionListViewState();
}

class _ShoppingSessionListViewState extends State<_ShoppingSessionView>
    with WidgetsBindingObserver {
  Timer? _debounceSearch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ShoppingSessionViewModel>().refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounceSearch?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShoppingSessionViewModel>();
    final isLeader = context.watch<SessionService>().isLeader;
    final shoppingSessions = vm.shoppingSessions;
    return Scaffold(
      backgroundColor: AppColor.transparent,
      extendBody: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(vm, isLeader),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: vm.refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchField(vm),
                      const SizedBox(height: 8),
                      _buildFilterBar(vm),
                      const SizedBox(height: 8),
                      _buildToggleSection(vm),
                      const SizedBox(height: 16),
                      _buildShoppingSessionsSection(vm, shoppingSessions),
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

  Widget _buildHeader(ShoppingSessionViewModel vm, bool isLeader) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Quản lý mua sắm',
            style: TextStyle(
              color: AppThemeColors.title.resolve(context),
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (isLeader)
            IconButtonWidget(
              onTap: () async {
                final members = await runAction(context, vm.groupMembers);
                if (members == null || !mounted) return;
                final submitData =
                    await showBaseModalBottomSheet<ShoppingSessionSubmitData>(
                      context: context,
                      title: 'Tạo phiên mua sắm mới',
                      icon: LucideIcons.shoppingCart,
                      subtitle: 'Hãy tạo phiên mua sắm để thêm các món cần mua',
                      isScrollable: false,
                      child: ShoppingSessionModal(
                        members: members,
                        currentUsername: context
                            .read<SessionService>()
                            .user
                            ?.username,
                      ),
                    );
                if (submitData == null || !mounted) return;

                final created = await runAction(
                  context,
                  () => vm.createSession(submitData),
                  success: 'Đã tạo phiên mua sắm. Hãy thêm các món cần mua.',
                );
                if (created == null || !mounted) return;

                await pushPage(
                  context,
                  ShoppingSessionDetailPage(
                    sessionId: created.id,
                    openAddItems: true,
                  ),
                );
                if (mounted) vm.refresh();
              },
              icon: LucideIcons.plus,
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField(ShoppingSessionViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(8),
          hintText: 'Tìm kiếm phiên mua sắm...',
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

  Widget _buildFilterBar(ShoppingSessionViewModel vm) {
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
              isSelected: vm.isCompleted == null,
              onSelected: () => vm.setCompleted(null),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: 'Chưa mua',
              isSelected: vm.isCompleted == false,
              onSelected: () => vm.setCompleted(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: 'Đã mua',
              isSelected: vm.isCompleted == true,
              onSelected: () => vm.setCompleted(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSection(ShoppingSessionViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: CustomSwitch(
        title: 'Phiên mua sắm của tôi',
        value: vm.isAssignedToMe,
        onChanged: (value) {
          vm.toggle();
        },
      ),
    );
  }

  Widget _buildShoppingSessionsSection(
    ShoppingSessionViewModel vm,
    List<ShoppingSession> shoppingSessions,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SectionTitle(
            'Danh sách phiên mua sắm',
            subtitle: '${shoppingSessions.length} phiên',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: shoppingSessions.isEmpty,
            onRetry: () => vm.load(),
            emptyText: 'Bạn chưa có phiên mua sắm nào.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: shoppingSessions.length,
              itemBuilder: (context, index) {
                final session = shoppingSessions[index];
                return _buildShoppingSessionCard(session);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingSessionCard(ShoppingSession session) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.name,
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ngày tạo: ${FormatUtils.formatDate(session.createdAt)}',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () async {
                  await pushPage(
                    context,
                    ShoppingSessionDetailPage(sessionId: session.id),
                  );
                  if (mounted) {
                    context.read<ShoppingSessionViewModel>().refresh();
                  }
                },
                icon: Icon(
                  LucideIcons.ellipsisVertical,
                  size: 24,
                  color: AppThemeColors.muted.resolve(context),
                ),
              ),
            ],
          ),
          Divider(
            height: 17,
            thickness: 1,
            color: AppThemeColors.divider.resolve(context),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Trạng thái',
                style: TextStyle(
                  color: AppThemeColors.muted.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              BadgeWidget(
                label: session.done
                    ? ShoppingStatus.bought.label
                    : ShoppingStatus.pending.label,
                badgeColor: session.done
                    ? AppThemeColors.emeraldBadge.resolve(context)
                    : AppThemeColors.amberBadge.resolve(context),
                labelColor: session.done
                    ? AppThemeColors.emeraldBadgeLabel.resolve(context)
                    : AppThemeColors.amberBadgeLabel.resolve(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InfoRow(label: 'Người mua', value: session.assignedTo.name),
          const SizedBox(height: 8),
          Column(
            children: [
              InfoRow(
                label: 'Tiến độ',
                value:
                    '${session.purchasedItemsCount}/${session.totalItems} món',
              ),
              const SizedBox(height: 4),
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppThemeColors.slateBorder.resolve(context),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: session.totalItems == 0
                      ? 0
                      : (session.purchasedItemsCount / session.totalItems)
                            .clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppThemeColors.primary.resolve(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppThemeColors.amberCard.resolve(context),
              border: Border.all(
                color: AppThemeColors.amberBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.filePenLine,
                      color: AppThemeColors.muted.resolve(context),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Ghi chú',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  session.note ?? 'Không có ghi chú',
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
<<<<<<< HEAD
=======
          const SizedBox(height: 8),
          Row(
            children: [
              if (context.read<SessionService>().isLeader) ...[
                Expanded(
                  child: OutlineButton(
                    onPressed: () {},
                    backgroundColor: AppColor.amber50,
                    label: 'Tạo phiên mới',
                    labelColor: AppColor.secondary,
                    icon: LucideIcons.copyPlus,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: OutlineButton(
                  onPressed: () async {
                    await pushPage(
                      context,
                      ShoppingSessionDetailPage(sessionId: session.id),
                    );
                  },
                  label: 'Xem chi tiết',
                  icon: LucideIcons.arrowRight,
                ),
              ),
            ],
          ),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
        ],
      ),
    );
  }
}
