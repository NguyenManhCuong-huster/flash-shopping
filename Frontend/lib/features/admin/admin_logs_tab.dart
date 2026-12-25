import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/widgets_common.dart';
import 'admin_view_model.dart';

class AdminLogsTab extends StatefulWidget {
  const AdminLogsTab({super.key});

  @override
  State<AdminLogsTab> createState() => _AdminLogsTabState();
}

class _AdminLogsTabState extends State<AdminLogsTab> {
  final _filterItemList = ['app', 'ai', 'system'];
  @override
  void initState() {
    super.initState();
    context.read<AdminViewModel>().loadMoreLogs();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final logs = vm.logs;
    return Column(
      children: [
        _buildFilterBar(vm, _filterItemList),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SectionTitle('Nhật ký hoạt động', subtitle: '${logs.length} hoạt động'),
              const SizedBox(height: 8),
              AsyncSection(
                loading: vm.logsLoading,
                error: vm.logsError,
                isEmpty: logs.isEmpty,
                onRetry: vm.loadMoreLogs,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.pixels > n.metrics.maxScrollExtent - 200) {
                      vm.loadMoreLogs();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemCount: logs.length + (vm.logsLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= logs.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final log = logs[index];
                      return Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppThemeColors.surface.resolve(context),
                          border: Border.all(
                            color: AppThemeColors.slateBorder.resolve(context),
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              log.source == 'ai'
                                  ? LucideIcons.bot
                                  : LucideIcons.user,
                              size: 24,
                              color: AppThemeColors.primary.resolve(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.action,
                                    style: TextStyle(
                                      color: AppThemeColors.text.resolve(
                                        context,
                                      ),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${FormatUtils.formatDateTime(log.occurredAt)} · ${log.actorEmail ?? 'hệ thống'}${log.entityType != null ? ' · ${log.entityType} #${log.entityId}' : ''}',
                                    style: TextStyle(
                                      color: AppThemeColors.mutedText.resolve(
                                        context,
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(AdminViewModel vm, List<String>? filterItems) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: FilterItem(
              label: 'Tất cả',
              isSelected: vm.logsSource == null,
              onSelected: () => vm.setLogSource(null),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: 'Ứng dụng',
              isSelected: vm.logsSource == 'app',
              onSelected: () => vm.setLogSource('app'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: 'Trợ lý AI',
              isSelected: vm.logsSource == 'ai',
              onSelected: () => vm.setLogSource('ai'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: FilterItem(
              label: 'Hệ thống',
              isSelected: vm.logsSource == 'system',
              onSelected: () => vm.setLogSource('system'),
            ),
          ),
        ],
      ),
    );
  }
}
