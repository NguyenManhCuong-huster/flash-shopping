import 'group_service.dart';
import '../auth/session_service.dart';
import '../user/user.dart';
import '../../core/api_client.dart';
import '../../core/base_view_model.dart';

class GroupViewModel extends BaseViewModel {
  GroupViewModel(this._groupService, this._sessionService);
  final GroupService _groupService;
  final SessionService _sessionService;

  Group? familyGroup;
  bool get hasFamilyGroup => _sessionService.hasFamilyGroup;
  bool get hasAnyGroup => _sessionService.hasAnyGroup;
  bool get isLeader => _sessionService.isLeader;
  int? get myId => _sessionService.user?.id;

  Future<void> load() => runLoad(() async {
    if (!_sessionService.hasFamilyGroup) {
      familyGroup = null;
      return;
    }
    try {
      final group = await _groupService.group();
      if (group.isPersonal) {
        familyGroup = null;
        return;
      }
      familyGroup = group;
    } on ApiException catch (e) {
      if (e.code == '00096') {
        // Đã bị xóa khỏi nhóm ở thiết bị khác
        await _sessionService.refreshProfile();
        familyGroup = null;
      } else {
        rethrow;
      }
    }
  });

  Future<void> createGroup(GroupSubmitData data) =>
      runSave(() async => familyGroup = await _groupService.createGroup(data.name));

  Future<void> rename(GroupSubmitData data) =>
      runSave(() async => familyGroup = await _groupService.renameGroup(data.name));

  Future<void> join(JoinGroupSubmitData data) =>
      runSave(() async => familyGroup = await _groupService.joinGroup(data.groupCode));

  Future<void> addMember(InviteMemberSubmitData data) =>
      runSave(() async => familyGroup = await _groupService.addMember(data.username));

  Future<void> remove(Member m) =>
      runSave(() async => familyGroup = await _groupService.removeMember(m.username));

  Future<void> transfer(Member m) =>
      runSave(() async => familyGroup = await _groupService.transferLeader(m.username));

  Future<void> leave() => runSave(() async {
    await _groupService.leaveGroup();
    familyGroup = null;
  });
}