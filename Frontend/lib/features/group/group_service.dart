import '../user/user.dart';
import 'group_repository.dart';
import '../auth/session_service.dart';

class GroupService {
  GroupService(this._groupRepo, this._sessionService);
  final GroupRepository _groupRepo;
  final SessionService _sessionService;

  Future<Group> group() => _groupRepo.getGroup();

  Future<Group> createGroup(String? name) async {
    final group = await _groupRepo.createGroup(
      name?.trim().isEmpty ?? true ? null : name!.trim(),
    );
    await _sessionService.refreshProfile();
    return group;
  }

  Future<Group> joinGroup(String groupCode) async {
    final group = await _groupRepo.join(groupCode.trim().toUpperCase());
    await _sessionService.refreshProfile();
    return group;
  }

  Future<Group> renameGroup(String name) => _groupRepo.rename(name.trim());
  Future<Group> addMember(String username) =>
      _groupRepo.addMember(username.trim());
  Future<Group> removeMember(String username) => _groupRepo.removeMember(username);

  Future<Group> transferLeader(String username) async {
    final group = await _groupRepo.transferLeader(username);
    await _sessionService.refreshProfile();
    return group;
  }

  Future<void> leaveGroup() async {
    await _groupRepo.leave();
    await _sessionService.refreshProfile();
  }
}
