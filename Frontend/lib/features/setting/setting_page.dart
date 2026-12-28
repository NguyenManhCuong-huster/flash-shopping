import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../user/profile_page.dart';
import '../user/user.dart';
import '../admin/admin_users_page.dart';
import '../admin/admin_catalog_page.dart';
import '../admin/admin_logs_page.dart';
import '../auth/session_service.dart';
import '../food/food_lists_page.dart';
import '../group/group_page.dart';
import '../recipe/recipe_lists_page.dart';
import '../recipe/recipe_suggestions_page.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/widgets_common.dart';
import '../stats/stats_page.dart';
import '../auth/login_page.dart';
import '../diet/my_diet_page.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionService>();
    final user = session.user;
    if (user == null) {
      return const LoginPage();
    }

    return Scaffold(
      backgroundColor: AppColor.transparent,
      extendBody: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileSection(context, user),
                    const SizedBox(height: 16),
                    _buildSettingsSection1(context),
                    const SizedBox(height: 16),
                    _buildSettingsSection2(context),
                    if (session.isSystemAdmin) ...[
                      const SizedBox(height: 16),
                      _buildAdminSection(context),
                    ],
                    const SizedBox(height: 16),
                    _buildLogoutButton(context, session),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        'Cài đặt',
        style: TextStyle(
          color: AppThemeColors.title.resolve(context),
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, User user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppThemeColors.mutedBackground.resolve(context),
            child: Text(
              user.name.isNotEmpty ? user.name[0] : '',
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  user.email,
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () => pushPage(context, const ProfilePage()),
            icon: Icon(
              LucideIcons.squarePen,
              size: 24,
              color: AppThemeColors.success.resolve(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quản trị hệ thống',
            style: TextStyle(
              color: AppThemeColors.mutedText.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppThemeColors.shadow.resolve(context),
                  blurRadius: 2,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
            child: Column(children: [
              _buildSettingItem(
                context,
                LucideIcons.userCog,
                'Quản lý người dùng',
                const AdminUsersPage(),
              ),
              Divider(
                height: 25,
                color: AppThemeColors.divider.resolve(context),
              ),
              _buildSettingItem(
                context,
                LucideIcons.archive,
                'Danh mục & đơn vị',
                const AdminCatalogPage(),
              ),
              Divider(
                height: 25,
                color: AppThemeColors.divider.resolve(context),
              ),
              _buildSettingItem(
                context,
                LucideIcons.clipboardList,
                'Nhật ký hoạt động',
                const AdminLogsPage(),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection1(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nhóm và dữ liệu',
            style: TextStyle(
              color: AppThemeColors.mutedText.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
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
              children: [
                _buildSettingItem(
                  context,
                  LucideIcons.userGroup,
                  'Quản lý nhóm',
                  const GroupPage(),
                ),
                Divider(
                  height: 25,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.groceries,
                  'Thực phẩm của nhóm',
                  const FoodsPage(),
                ),
                Divider(
                  height: 25,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.chartPie,
                  'Thống kê & báo cáo',
                  const StatsPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection2(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mua sắm và bữa ăn',
            style: TextStyle(
              color: AppThemeColors.mutedText.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildSettingItem(
                  context,
                  LucideIcons.bookOpenText,
                  'Công thức nấu ăn',
                  const RecipesPage(),
                ),
                Divider(
                  height: 25,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.squareSparkles,
                  'Gợi ý món ăn',
                  const RecipeSuggestionsPage(),
                ),
                Divider(
                  height: 25,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.salad,
                  'Chế độ ăn của tôi',
                  const MyDietPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context,
    IconData icon,
    String title,
    Widget page,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pushPage(context, page),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppThemeColors.emeraldCard.resolve(context),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              icon,
              size: 16,
              color: AppThemeColors.primary.resolve(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            LucideIcons.chevronRight,
            size: 24,
            color: AppThemeColors.mutedBackground.resolve(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, SessionService session) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: PrimaryButton(
        saving: false,
        onPressed: () async {
          if (await confirmDialog(
            context: context,
            icon: LucideIcons.logOut,
            title: 'Đăng xuất',
            message: 'Bạn muốn đăng xuất khỏi thiết bị này?',
            confirmText: 'Đăng xuất',
          )) {
            await session.logout();
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            }
          }
        },
        buttonColor: AppThemeColors.danger.resolve(context),
        label: 'Đăng xuất',
      ),
    );
  }
}
