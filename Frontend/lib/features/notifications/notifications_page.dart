import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../stats/insight_service.dart';
import 'misc.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/widgets_common.dart';
import 'notification_view_model.dart';
import 'notification_router.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => NotificationsViewModel(c.read<InsightService>())..load(),
    child: const _NotificationsView(),
  );
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();
  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  bool _isRead = false;

  List<AppNotification> filterNotifications(
    List<AppNotification> notifications,
  ) {
    return notifications.where((notification) {
      final matchesReadFilter = notification.isRead == _isRead;
      return matchesReadFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();
    final notifications = vm.notifications;
    final filteredNotifications = filterNotifications(notifications);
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
                child: RefreshIndicator(
                  onRefresh: vm.refresh,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildFilterBar(),
                        const SizedBox(height: 16),
                        _buildNotificationsSection(
                          context,
                          vm,
                          filteredNotifications,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, NotificationsViewModel vm) {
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
            'Thông báo',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.checkCheck,
            onTap: vm.notifications.any((n) => !n.isRead)
                ? () => runAction(context, vm.markAllRead)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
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
              label: 'Chưa đọc',
              isSelected: !_isRead,
              onSelected: () {
                setState(() => _isRead = false);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilterItem(
              label: 'Đã đọc',
              isSelected: _isRead,
              onSelected: () {
                setState(() => _isRead = true);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsSection(
    BuildContext context,
    NotificationsViewModel vm,
    List<AppNotification> notifications,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: AsyncSection(
        loading: vm.loading,
        error: vm.loadError,
        isEmpty: notifications.isEmpty,
        onRetry: vm.load,
        emptyText:
            'Không có thông báo nào.',
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels > n.metrics.maxScrollExtent - 200)
              vm.loadMore();
            return false;
          },
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _buildNotificationCard(context, vm, notification);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationsViewModel vm,
    AppNotification notification,
  ) {
    final isRead = notification.isRead;
    final hasRoute = notification.type.routeName != null;
    return GestureDetector(
      onTap: () async {
        if (!isRead) {
          await runAction(context, () => vm.markRead(notification));
        }
        await NotificationRouter.navigateTo(context, notification);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppThemeColors.surface.resolve(context),
          border: Border.all(
            color: AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: notification.type.badgeColor.resolve(context),
                border: Border.all(color: notification.type.borderColor.resolve(context)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                notification.type.icon,
                size: 16,
                color: notification.type.color.resolve(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      color: isRead
                          ? AppThemeColors.mutedText.resolve(context)
                          : AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
                  Text(
                    notification.body,
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hasRoute) ...[
                  Icon(
                    LucideIcons.chevronRight,
                    size: 24,
                    color: AppThemeColors.mutedBackground.resolve(context),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  FormatUtils.relativeTime(notification.createdAt),
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
