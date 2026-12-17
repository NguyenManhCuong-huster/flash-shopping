import 'group_service.dart';
import '../auth/session_service.dart';
import '../diet/diet.dart';
import '../diet/diet_service.dart';
import '../user/user.dart';
import '../../core/api_client.dart';
import '../../core/base_view_model.dart';

class GroupViewModel extends BaseViewModel {
  GroupViewModel(this._groupService, this._sessionService, this._dietService);
  final GroupService _groupService;
  final SessionService _sessionService;
  final DietService _dietService;

  Group? familyGroup;
  GroupDiets? groupDiets;
  bool get hasFamilyGroup => _sessionService.hasFamilyGroup;
  bool get hasAnyGroup => _sessionService.hasAnyGroup;
  bool get isLeader => _sessionService.isLeader;
  int? get myId => _sessionService.user?.id;

  MemberDiet? dietOf(int userId) {
    final list = groupDiets?.members;
    if (list == null) return null;
    for (final m in list) {
      if (m.userId == userId) return m;
    }
    return null;
  }

  Future<void> load() => runLoad(() async {
    if (!_sessionService.hasFamilyGroup) {
      familyGroup = null;
      groupDiets = null;
      return;
    }
    try {
      final group = await _groupService.group();
      if (group.isPersonal) {
        familyGroup = null;
        groupDiets = null;
        return;
      }
      familyGroup = group;
      try {
        groupDiets = await _dietService.groupDiets();
      } catch (_) {}
    } on ApiException catch (e) {
      if (e.code == '00096') {
        // Đã bị xóa khỏi nhóm ở thiết bị khác
        await _sessionService.refreshProfile();
        familyGroup = null;
        groupDiets = null;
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