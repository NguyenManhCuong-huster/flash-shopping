import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/format.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/filter_item.dart';
import '../../core/widgets/widgets_common.dart';
import '../notifications/misc.dart';
import 'admin_service.dart';
import 'admin_view_model.dart';

class AdminLogsPage extends StatelessWidget {
  const AdminLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          AdminViewModel(context.read<AdminService>())..loadMoreLogs(),
      child: const _AdminLogsView(),
    );
  }
}

class _AdminLogsView extends StatefulWidget {
  const _AdminLogsView();

  @override
  State<_AdminLogsView> createState() => _AdminLogsViewState();
}

class _AdminLogsViewState extends State<_AdminLogsView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final logs = vm.logs;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: vm.refreshUsers,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildFilterBar(vm),
                        const SizedBox(height: 16),
                        _buildLogsSection(vm, logs),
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

  Widget _buildHeader() {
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
            'Nhật ký hoạt động',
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

  Widget _buildFilterBar(AdminViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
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
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: 'Ứng dụng',
              isSelected: vm.logsSource == 'app',
              onSelected: () => vm.setLogSource('app'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilterItem(
              label: 'Trợ lý AI',
              isSelected: vm.logsSource == 'ai',
              onSelected: () => vm.setLogSource('ai'),
            ),
          ),
          const SizedBox(width: 6),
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

  Widget _buildLogsSection(AdminViewModel vm, List<AuditLog> logs) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Danh sách hoạt động',
            subtitle: '${logs.length} hoạt động',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.logsLoading,
            error: vm.logsError,
            isEmpty: logs.isEmpty,
            onRetry: vm.loadMoreLogs,
            emptyText: 'Không có hoạt động nào được tìm thấy. Vui lòng thử lại',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                return _buildLogCard(vm, log);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(AdminViewModel vm, AuditLog log) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.surface.resolve(context)),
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
          Text(
            log.action,
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${FormatUtils.formatDateTime(log.occurredAt)} · ${log.actorEmail ?? 'hệ thống'}${log.entityType != null ? ' · ${log.entityType} #${log.entityId}' : ''}',
            style: TextStyle(
              color: AppThemeColors.mutedText.resolve(context),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
