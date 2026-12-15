import '../../core/model_common.dart';
import '../user/user.dart';
import '../../core/api_client.dart';

/// UC02: nhóm gia đình.
class GroupRepository {
  GroupRepository(this._api);
  final ApiClient _api;

  Group _group(ApiResponse r) => Group.fromJson(asJson(r.map['group']));

  Future<Group> getGroup() async => _group(await _api.get('/user/group'));
  Future<Group> createGroup(String? name) async => _group(await _api.post('/user/group', data: {'name': name}));
  Future<Group> join(String groupCode) async => _group(await _api.post('/user/group/join', data: {'groupCode': groupCode}));
  Future<Group> rename(String name) async => _group(await _api.put('/user/group', data: {'name': name}));
  Future<Group> addMember(String username) async => _group(await _api.post('/user/group/add', data: {'username': username}));
  Future<Group> removeMember(String username) async => _group(await _api.delete('/user/group', data: {'username': username}));
  Future<Group> transferLeader(String username) async => _group(await _api.put('/user/group/leader', data: {'username': username}));
  Future<void> leave() => _api.post('/user/group/leave');
}
