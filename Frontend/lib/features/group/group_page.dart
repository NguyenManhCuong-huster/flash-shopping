import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'group_service.dart';
import 'group_modal.dart';
import 'group_view_model.dart';
import 'invite_member_modal.dart';
import 'join_group_modal.dart';
import '../auth/session_service.dart';
import '../diet/diet_service.dart';
import '../user/user.dart';
import '../../core/utils/app_colors.dart';
<<<<<<< HEAD
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/custom_text_button.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/widgets_common.dart';

/// UC02 - Quản lý nhóm gia đình.
class GroupPage extends StatelessWidget {
  const GroupPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => GroupViewModel(
      c.read<GroupService>(),
      c.read<SessionService>(),
      c.read<DietService>(),
    )..load(),
    child: const _GroupView(),
  );
}

class _GroupView extends StatelessWidget {
  const _GroupView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    final group = vm.familyGroup;
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      extendBody: true,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, vm),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
<<<<<<< HEAD
                child: !vm.hasFamilyGroup
                    ? _buildCreateOrJoinGroupSection(context, vm)
                    : AsyncSection(
                        loading: vm.loading,
                        error: vm.loadError,
                        isEmpty: group == null,
                        onRetry: vm.load,
                        emptyText: 'Không tải được thông tin nhóm.',
                        child: group == null
                            ? const SizedBox.shrink()
                            : Column(
                                children: [
                                  _buildGroupCard(context, vm, group),
                                  const SizedBox(height: 16),
                                  _buildMemberSection(context, vm, group),
                                  const SizedBox(height: 16),
                                  _buildLeaveButton(context, vm, group),
                                ],
                              ),
                      ),
=======
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildHeader(context, vm),
                    const SizedBox(height: 16),
                    if (!vm.hasGroup)
                      _buildCreateOrJoinGroupSection(context, vm)
                    else ...[
                      const SizedBox(height: 16),
                      if (vm.group != null) _buildGroupCard(context, vm),
                      const SizedBox(height: 16),
                      _buildMemberSection(context, vm),
                    ],
                  ],
                ),
                // : AsyncSection(
                //     loading: vm.loading,
                //     error: vm.loadError,
                //     isEmpty: g == null,
                //     onRetry: vm.load,
                //     child: ListView(
                //       children: [
                //         const Padding(
                //           padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                //           child: Text(
                //             'Thành viên chia sẻ chung danh sách mua sắm, tủ lạnh, công thức và kế hoạch bữa ăn.',
                //             style: TextStyle(color: AppColor.muted),
                //           ),
                //         ),
                //         for (final m in g?.members ?? const <Member>[])
                //           _memberTile(context, vm, m),
                //         const SizedBox(height: 16),
                //         Padding(
                //           padding: const EdgeInsets.symmetric(horizontal: 16),
                //           child: OutlinedButton.icon(
                //             style: OutlinedButton.styleFrom(
                //               foregroundColor: AppColor.danger,
                //             ),
                //             onPressed: () async {
                //               final alone = (g?.members.length ?? 0) <= 1;
                //               final ok = await confirmDialog(
                //                 context,
                //                 title: 'Rời nhóm',
                //                 message: alone
                //                     ? 'Bạn là thành viên cuối cùng. Rời nhóm sẽ GIẢI TÁN nhóm và xóa toàn bộ dữ liệu của nhóm.'
                //                     : 'Bạn sẽ không còn xem được dữ liệu của nhóm.',
                //                 confirmText: 'Rời nhóm',
                //               );
                //               if (ok && context.mounted)
                //                 await runAction(
                //                   context,
                //                   vm.leave,
                //                   success: 'Đã rời nhóm',
                //                 );
                //             },
                //             icon: const Icon(Icons.logout),
                //             label: const Text('Rời nhóm'),
                //           ),
                //         ),
                //         const SizedBox(height: 90),
                //       ],
                //     ),
                //   ),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, GroupViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () => Navigator.pop(context),
          ),
          Text(
            'Nhóm gia đình',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (vm.hasFamilyGroup && vm.isLeader)
            IconButtonWidget(
              icon: LucideIcons.squarePen,
              onTap: () => _renameGroup(context, vm),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Future<void> _renameGroup(BuildContext context, GroupViewModel vm) async {
    final submitData = await showBaseModalBottomSheet<GroupSubmitData>(
      context: context,
      title: 'Đổi tên nhóm',
      icon: LucideIcons.squarePen,
      subtitle: 'Tên nhóm mới sẽ hiển thị với các thành viên khác.',
      isScrollable: false,
      child: GroupModal(group: vm.familyGroup),
    );
    if (submitData == null || !context.mounted) return;

    await runAction(context, () async {
      await vm.rename(submitData);
      return true;
    }, success: 'Đã đổi tên nhóm');
  }

  Future<void> _createGroup(BuildContext context, GroupViewModel vm) async {
    final submitData = await showBaseModalBottomSheet<GroupSubmitData>(
      context: context,
      title: 'Tạo nhóm mới',
      icon: LucideIcons.userStar,
      subtitle: 'Người tạo nhóm trở thành trưởng nhóm.',
      isScrollable: false,
      child: const GroupModal(),
    );
    if (submitData == null || !context.mounted) return;

    await runAction(context, () async {
      await vm.createGroup(submitData);
      return true;
    }, success: 'Đã tạo nhóm thành công');
  }

  Future<void> _joinGroup(BuildContext context, GroupViewModel vm) async {
    final submitData = await showBaseModalBottomSheet<JoinGroupSubmitData>(
      context: context,
      title: 'Tham gia nhóm',
      icon: LucideIcons.logIn,
      subtitle:
          'Nhập mã nhóm do trưởng nhóm chia sẻ. Bạn sẽ là thành viên của nhóm.',
      isScrollable: false,
      child: const JoinGroupModal(),
    );
    if (submitData == null || !context.mounted) return;

    await runAction(context, () async {
      await vm.join(submitData);
      return true;
    }, success: 'Đã tham gia nhóm');
  }

  Future<void> _addMember(
    BuildContext context,
    GroupViewModel vm,
    Group group,
  ) async {
    final submitData = await showBaseModalBottomSheet<InviteMemberSubmitData>(
      context: context,
      title: 'Thêm thành viên mới',
      icon: LucideIcons.userPlus,
      subtitle: 'Nhập tên người dùng của người bạn muốn thêm vào nhóm.',
      isScrollable: false,
      child: InviteMemberModal(
        currentUsernames: group.members.map((m) => m.username).toList(),
      ),
    );
    if (submitData == null || !context.mounted) return;

    await runAction(context, () async {
      await vm.addMember(submitData);
      return true;
    }, success: 'Đã thêm ${submitData.username} vào nhóm');
  }

  Future<void> _copyCode(BuildContext context, Group group) async {
    await Clipboard.setData(ClipboardData(text: group.groupCode));
    if (!context.mounted) return;
    showToastMessage(context, 'Đã sao chép mã nhóm: ${group.groupCode}');
  }

  Future<void> _leaveGroup(
    BuildContext context,
    GroupViewModel vm,
    Group group,
  ) async {
    final alone = group.members.length <= 1;
    final confirmed = await confirmDialog(
      context: context,
      icon: LucideIcons.logOut,
      title: 'Rời nhóm',
      message: alone
          ? 'Bạn là thành viên cuối cùng. Rời nhóm sẽ giải tán nhóm và xóa toàn bộ dữ liệu của nhóm.'
          : 'Bạn sẽ không còn xem được dữ liệu của nhóm.',
      confirmText: 'Rời nhóm',
    );
    if (!confirmed || !context.mounted) return;

    await runAction(context, () async {
      await vm.leave();
      return true;
    }, success: 'Đã rời nhóm');
  }

  Future<void> _transferLeader(
    BuildContext context,
    GroupViewModel vm,
    Member member,
  ) async {
    final confirmed = await confirmDialog(
      context: context,
      icon: LucideIcons.crown,
      title: 'Chuyển quyền trưởng nhóm',
      message:
          '${member.name} sẽ trở thành trưởng nhóm, bạn trở thành thành viên.',
      confirmText: 'Chuyển',
      danger: false,
    );
    if (!confirmed || !context.mounted) return;

    await runAction(context, () async {
      await vm.transfer(member);
      return true;
    }, success: 'Đã chuyển quyền trưởng nhóm');
  }

  Future<void> _removeMember(
    BuildContext context,
    GroupViewModel vm,
    Member member,
  ) async {
    final confirmed = await confirmDialog(
      context: context,
      icon: LucideIcons.trash2,
      title: 'Xóa thành viên',
      message:
          'Xóa ${member.name} khỏi nhóm? Các danh sách giao cho người này sẽ chuyển về "chưa giao".',
    );
    if (!confirmed || !context.mounted) return;

    final ok = await runAction(context, () async {
      await vm.remove(member);
      return true;
    }, success: 'Đã xóa ${member.name} khỏi nhóm');
    if (ok == true) {
      vm.load();
    }
  }

  Widget _buildCreateOrJoinGroupSection(
    BuildContext context,
    GroupViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppThemeColors.shadow.resolve(context),
                  blurRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              LucideIcons.usersCollaboration,
              size: 32,
              color: AppThemeColors.muted.resolve(context),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bạn chưa có nhóm gia đình',
            style: TextStyle(
              color: AppColor.emerald500,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tạo nhóm mới hoặc tham gia nhóm bằng mã để chia sẻ danh sách mua sắm, tủ lạnh, công thức và kế hoạch bữa ăn',
            style: TextStyle(
              color: AppThemeColors.muted.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: vm.saving,
            onPressed: () => _createGroup(context, vm),
            label: 'Tạo nhóm mới',
          ),
          const SizedBox(height: 8),
          OutlineButton(
<<<<<<< HEAD
            onPressed: () async {
              final submitData =
                  await showBaseModalBottomSheet<JoinGroupSubmitData>(
                    context: context,
                    title: 'Tham gia nhóm',
                    icon: LucideIcons.logIn,
                    subtitle:
                        'Nhập mã nhóm do trưởng nhóm chia sẻ. Bạn sẽ là thành viên của nhóm.',
                    isScrollable: false,
                    child: const JoinGroupModal(),
                  );
              if (submitData == null || !context.mounted) return;

              await runAction(context, () async {
                await vm.join(submitData);
                return true;
              }, success: 'Đã tham gia nhóm');
            },
=======
            // Chưa có mã mời: trưởng nhóm thêm thành viên theo tên người dùng
            onPressed: () => showMessage(
              context,
              'Hãy gửi tên người dùng @${context.read<SessionService>().user?.username ?? ''} cho trưởng nhóm để được thêm vào nhóm.',
            ),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
            backgroundColor: AppColor.amber50,
            labelColor: AppColor.amber500,
            label: 'Tham gia nhóm có sẵn',
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildGroupCard(BuildContext context, GroupViewModel vm, Group group) {
    final shownMembers = group.members.take(5).toList();
=======
  Widget _buildGroupCard(BuildContext context, GroupViewModel vm) {
    final Group group = vm.group!;
    final Member? leader = group.members.where((m) => m.role == 'admin').firstOrNull;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: AppThemeColors.amberGradient.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: TextStyle(
                        color: AppThemeColors.secondary.resolve(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Ngày tạo: ${FormatUtils.formatDate(group.createdAt)}',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      height: 36,
                      width: shownMembers.isEmpty
                          ? 0
                          : (shownMembers.length - 1) * 24.0 + 36,
                      child: Stack(
                        children: [
                          for (var i = 0; i < shownMembers.length; i++)
                            Positioned(
                              left: i * 24.0,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppThemeColors.slateBorder.resolve(
                                      context,
                                    ),
                                    width: 2,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppThemeColors.slateCard
                                      .resolve(context),
                                  child: Text(
                                    shownMembers[i].name.isNotEmpty
                                        ? shownMembers[i].name[0]
                                        : '',
                                    style: TextStyle(
                                      color: AppThemeColors.muted.resolve(
                                        context,
                                      ),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (group.members.length > 5) ...[
                      const SizedBox(width: 16),
                      Text(
                        '+${group.members.length - 5}',
                        style: TextStyle(
                          color: AppThemeColors.muted.resolve(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Column(
              children: [
                InfoRow(
                  label: 'Trưởng nhóm',
                  value: group.leader?.name ?? 'Chưa có',
                ),
<<<<<<< HEAD
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mã nhóm',
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    CustomTextButton(
                      icon: LucideIcons.copy,
                      iconColor: AppThemeColors.muted.resolve(context),
                      label: group.groupCode,
                      onPressed: () => _copyCode(context, group),
                    ),
                  ],
                ),
=======
                InfoRow(label: 'Trưởng nhóm', value: leader?.name ?? '—'),
                const SizedBox(height: 8),
                if (vm.isLeader) ...[
                  OutlineButton(
                    onPressed: () {
                      showBaseModalBottomSheet(
                        context: context,
                        title: 'Mời thành viên mới',
                        icon: LucideIcons.userPlus,
                        subtitle: 'Nhập tên người dùng của người bạn muốn mời.',
                        child: InviteMemberModal(onAdd: vm.add),
                      );
                    },
                    label: 'Thêm thành viên',
                  ),
                ],
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
              ],
            ),
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildMemberSection(
    BuildContext context,
    GroupViewModel vm,
    Group group,
  ) {
=======
  Widget _buildMemberSection(BuildContext context, GroupViewModel vm) {
    final group = vm.group;
    if (group == null) return const SizedBox();
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Danh sách thành viên',
            onPress: () => _addMember(context, vm, group),
            subtitle: 'Thêm thành viên',
          ),
          const SizedBox(height: 8),
          if (group.members.isEmpty)
            const EmptyStateWidget(
              message: 'Chưa có thành viên nào trong nhóm.',
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: group.members.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) =>
                  _buildMemberItemCard(context, vm, group.members[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildMemberItemCard(
    BuildContext context,
    GroupViewModel vm,
    Member member,
  ) {
    final isMe = member.id == vm.myId;
    final diet = vm.dietOf(member.id);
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
            backgroundColor: AppThemeColors.slateCard.resolve(context),
            child: Text(
              member.name.isNotEmpty ? member.name[0] : '',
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
                  isMe ? '${member.name} (bạn)' : member.name,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '@${member.username}',
                  style: TextStyle(
                    color: AppThemeColors.muted.resolve(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (diet != null) ...[
                  const SizedBox(height: 6),
                  diet.dietTypes.isEmpty
                      ? Text(
                          'Ăn bình thường',
                          style: TextStyle(
                            color: AppThemeColors.muted.resolve(context),
                            fontSize: 12,
                          ),
                        )
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: diet.dietTypes
                              .map(
                                (p) => BadgeWidget(
                                  label: p.name,
                                  badgeColor: AppColor.sky100,
                                  labelColor: AppColor.sky700,
                                ),
                              )
                              .toList(),
                        ),
                  if (diet.note != null && diet.note!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Ghi chú: ${diet.note}',
                        style: TextStyle(
                          color: AppThemeColors.muted.resolve(context),
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          if (member.isLeader)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppThemeColors.amberCard.resolve(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.crown,
                size: 24,
                color: AppThemeColors.secondary.resolve(context),
              ),
            ),
          if (vm.isLeader && !isMe) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: () async {
                final confirmed = await confirmDialog(
                  context: context,
                  icon: LucideIcons.userShield,
                  title: 'Chuyển quyền trưởng nhóm',
                  message:
                      '${member.name} sẽ trở thành trưởng nhóm, bạn trở thành thành viên.',
                  confirmText: 'Chuyển',
                  danger: false,
                );
                if (!confirmed || !context.mounted) return;

                final ok = await runAction(context, () async {
                  await vm.transfer(member);
                  return true;
                }, success: 'Đã chuyển quyền trưởng nhóm');
                if (ok == true) {
                  vm.load();
                }
              },
              icon: const Icon(
                LucideIcons.userShield,
                size: 24,
                color: AppColor.green500,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () async {
                final confirmed = await confirmDialog(
                  context: context,
                  icon: LucideIcons.trash2,
                  title: 'Xóa thành viên',
                  message:
                      'Xóa ${member.name} khỏi nhóm? Các danh sách giao cho người này sẽ chuyển về "chưa giao".',
                );
                if (!confirmed || !context.mounted) return;

                final ok = await runAction(context, () async {
                  await vm.remove(member);
                  return true;
                }, success: 'Đã xóa ${member.name} khỏi nhóm');
                if (ok == true) {
                  vm.load();
                }
              },
              icon: const Icon(
                LucideIcons.trash2,
                size: 24,
                color: AppColor.red500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLeaveButton(
    BuildContext context,
    GroupViewModel vm,
    Group group,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: PrimaryButton(
        saving: false,
        onPressed: () => _leaveGroup(context, vm, group),
        buttonColor: AppThemeColors.danger.resolve(context),
        label: 'Rời nhóm',
      ),
    );
  }
}
