import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/tab_bar.dart';
import 'admin_service.dart';
import 'admin_catalog_tab.dart';
import 'admin_logs_tab.dart';
import 'admin_users_tab.dart';
import 'admin_view_model.dart';

/// UC11 - Quản trị hệ thống: người dùng, danh mục, đơn vị, nhật ký.
/// Quản trị viên không xem được dữ liệu riêng của từng gia đình.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) => _AdminPageView();
}

class _AdminPageView extends StatefulWidget {
  const _AdminPageView();

  @override
  State<_AdminPageView> createState() => _AdminPageViewState();
}

class _AdminPageViewState extends State<_AdminPageView> {
  String _selectedSection = 'users';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminViewModel(context.read<AdminService>()),
      child: Builder(
        builder: (context) => Container(
          decoration: BoxDecoration(
            gradient: AppThemeColors.backGroundGradient.resolve(context),
          ),
          child: Scaffold(
            backgroundColor: AppColor.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 16),
                  _buildTabBar(context),
                  const SizedBox(height: 16),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => _refresh(context),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: _buildSelectedTab(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context) {
    final vm = context.read<AdminViewModel>();
    switch (_selectedSection) {
      case 'category':
      case 'unit':
        return vm.loadCatalog(_selectedSection);
      case 'logs':
        return vm.setLogSource(vm.logsSource);
      case 'users':
      default:
        return vm.loadUsers();
    }
  }

  Widget _buildSelectedTab() {
    switch (_selectedSection) {
      case 'category':
        return const AdminCatalogTab(kind: 'category');
      case 'unit':
        return const AdminCatalogTab(kind: 'unit');
      case 'logs':
        return const AdminLogsTab();
      case 'users':
      default:
        return const AdminUsersTab();
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              'Quản trị hệ thống',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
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
            child: TabBarWidget(
              label: 'Người dùng',
              isSelected: _selectedSection == 'users',
              onSelected: () => setState(() => _selectedSection = 'users'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TabBarWidget(
              label: 'Danh mục',
              isSelected: _selectedSection == 'category',
              onSelected: () => setState(() => _selectedSection = 'category'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TabBarWidget(
              label: 'Đơn vị',
              isSelected: _selectedSection == 'unit',
              onSelected: () => setState(() => _selectedSection = 'unit'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TabBarWidget(
              label: 'Nhật ký',
              isSelected: _selectedSection == 'logs',
              onSelected: () => setState(() => _selectedSection = 'logs'),
            ),
          ),
        ],
      ),
    );
  }
}
