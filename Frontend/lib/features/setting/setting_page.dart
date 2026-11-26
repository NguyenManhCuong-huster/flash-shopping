import 'package:di_cho_tien_loi/core/widgets/buttons/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../user/user.dart';
import '../auth/session_service.dart';
import '../admin/admin_page.dart';
import '../ai/ai_conversation_lists_page.dart';
import '../food/food_lists_page.dart';
import '../group/group_page.dart';
import '../recipe/recipe_lists_page.dart';
import '../recipe/recipe_suggestions_page.dart';
import '../../core/theme_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../user/profile_page.dart';
import '../../core/widgets/widgets_common.dart';
import '../stats/stats_page.dart';
import '../auth/login_page.dart';
import '../diet/diet_page.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionService>();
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
                    const SizedBox(height: 16),
                    _buildSettingsSection3(context),
                    if (session.isSystemAdmin) ...[
                      const SizedBox(height: 16),
                      _buildSettingItem(
                        context,
                        Icons.admin_panel_settings_outlined,
                        'Quản trị hệ thống',
                        const AdminPage(),
                      ),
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
      child: GestureDetector(
        onTap: () => pushPage(context, const ProfilePage()),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppThemeColors.surface.resolve(context),
            border: Border.all(
              color: AppThemeColors.slateBorder.resolve(context),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppThemeColors.slateBorder.resolve(context),
                child: Text(
                  user.name.isNotEmpty ? user.name[0] : '',
                  style: TextStyle(
                    color: AppThemeColors.muted.resolve(context),
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 16),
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
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                LucideIcons.squarePen,
                size: 24,
                color: AppThemeColors.muted.resolve(context),
              ),
            ],
          ),
        ),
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
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(6),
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
                  LucideIcons.userGroup,
                  'Nhóm gia đình',
                  const GroupPage(),
                ),
                Divider(
                  height: 17,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.chartPie,
                  'Thống kê & báo cáo',
                  const StatsPage(),
                ),
                Divider(
                  height: 17,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.bot,
                  'Trợ lý AI',
                  const AiConversationsPage(),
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
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(6),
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
                  LucideIcons.groceries,
                  'Thực phẩm của nhóm',
                  const FoodsPage(),
                ),
                Divider(
                  height: 17,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.bookOpenText,
                  'Công thức nấu ăn',
                  const RecipesPage(),
                ),
                Divider(
                  height: 17,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.squareSparkles,
                  'Gợi ý món từ tủ lạnh',
                  const RecipeSuggestionsPage(),
                ),
                const Divider(
                  height: 17,
                  thickness: 1,
                  color: AppColor.gray200,
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.salad,
                  'Thực đơn đặc biệt',
                  const DietPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection3(BuildContext context) {
    final theme = context.watch<ThemeService>();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cài đặt khác',
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildToggleSettingItem(
                  context,
                  LucideIcons.moon,
                  'Chế độ tối',
                  theme.mode == ThemeMode.dark,
                  (value) =>
                      theme.setMode(value ? ThemeMode.dark : ThemeMode.light),
                ),
                Divider(
                  height: 17,
                  thickness: 1,
                  color: AppThemeColors.divider.resolve(context),
                ),
                _buildSettingItem(
                  context,
                  LucideIcons.bell,
                  'Thông báo',
                  const GroupPage(),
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
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 24,
              color: AppThemeColors.primary.resolve(context),
            ),
          ),
          const SizedBox(width: 16),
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
          Icon(
            LucideIcons.chevronRight,
            size: 24,
            color: AppThemeColors.muted.resolve(context),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSettingItem(
    BuildContext context,
    IconData icon,
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppThemeColors.emeraldCard.resolve(context),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 24,
            color: AppThemeColors.primary.resolve(context),
          ),
        ),
        const SizedBox(width: 16),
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
        GestureDetector(
          onTap: () => onChanged(!value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 60,
            height: 32,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: value
                  ? AppThemeColors.primary.resolve(context)
                  : AppColor.slate500,
              borderRadius: BorderRadius.circular(999),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColor.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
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
