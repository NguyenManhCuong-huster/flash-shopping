import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../auth/session_service.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/widgets_common.dart';
import 'admin_view_model.dart';
import '../user/user.dart';

class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({super.key});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  Timer? _debounceSearch;

  @override
  void initState() {
    super.initState();
    context.read<AdminViewModel>().loadUsers();
  }

  @override
  void dispose() {
    _debounceSearch?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final users = vm.users;
    final myId = context.read<SessionService>().user?.id;
    return Column(
      children: [
        _buildSearchField(vm),
        const SizedBox(height: 16),
        _buildUsersSection(vm, users, myId),
      ],
    );
  }

  Widget _buildSearchField(AdminViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(8),
          hintText: 'Tìm người dùng theo email, tên người dùng...',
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
            if (!mounted) return;
            context.read<AdminViewModel>().loadUsers(query: value);
          });
        },
      ),
    );
  }

  Widget _buildUsersSection(AdminViewModel vm, List<User> users, int? myId) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Danh sách người dùng'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.usersLoading,
            error: vm.usersError,
            isEmpty: users.isEmpty,
            onRetry: vm.loadUsers,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final me = user.id == myId;
                return _buildUserCard(vm, user, me);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(AdminViewModel vm, User user, bool isMe) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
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
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user.email,
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (user.isSystemAdmin || !user.isActive) ...[
            Row(
              children: [
                if (user.isSystemAdmin)
                  BadgeWidget(
                    label: 'Admin',
                    badgeColor: AppThemeColors.amberBadge.resolve(context),
                    labelColor: AppThemeColors.amberBadgeLabel.resolve(context),
                  ),
                if (!user.isActive)
                  BadgeWidget(
                    label: 'Đã khóa',
                    badgeColor: AppThemeColors.redBadge.resolve(context),
                    labelColor: AppThemeColors.redBadgeLabel.resolve(context),
                  ),
              ],
            ),
            const SizedBox(width: 8),
          ],
          if (!isMe) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    user.isActive ? LucideIcons.lock : LucideIcons.lockOpen,
                    color: user.isActive
                        ? AppThemeColors.danger.resolve(context)
                        : AppThemeColors.success.resolve(context),
                  ),
                  onPressed: () async {
                    if (user.isActive) {
                      final confirm = await confirmDialog(
                        context: context,
                        icon: LucideIcons.lock,
                        title: 'Khóa tài khoản',
                        message:
                            'Khóa ${user.email}? Người dùng bị đăng xuất khỏi mọi thiết bị.',
                        confirmText: 'Khóa',
                      );

                      if (!confirm || !context.mounted) return;
                    }

                    if (!context.mounted) return;

                    await runAction(
                      context,
                      () => vm.setUserActive(user, !user.isActive),
                      success: user.isActive
                          ? 'Đã khóa tài khoản'
                          : 'Đã mở khóa tài khoản',
                    );
                  },
                ),
                const SizedBox(width: 8),
                // Cấp / Thu hồi quyền quản trị
                IconButton(
                  icon: Icon(
                    user.isSystemAdmin
                        ? LucideIcons.shieldCheck
                        : LucideIcons.shield,
                    color: AppThemeColors.warning.resolve(context),
                  ),
                  onPressed: () async {
                    final isGranting = !user.isSystemAdmin;

                    if (isGranting) {
                      final confirm = await confirmDialog(
                        context: context,
                        icon: LucideIcons.shieldCheck,
                        title: 'Cấp quyền quản trị',
                        message:
                            'Bạn có chắc chắn muốn cấp quyền quản trị cho ${user.email}?',
                        confirmText: 'Cấp quyền',
                      );

                      if (!confirm || !context.mounted) return;
                    }

                    if (!context.mounted) return;

                    await runAction(
                      context,
                      () => vm.setUserAdmin(user, !user.isSystemAdmin),
                      success: isGranting
                          ? 'Đã cấp quyền quản trị'
                          : 'Đã thu hồi quyền quản trị',
                    );
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
