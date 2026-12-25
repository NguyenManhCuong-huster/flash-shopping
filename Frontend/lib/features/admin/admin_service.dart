import '../../core/model_common.dart';
import '../notifications/misc.dart';
import '../user/user.dart';
import '../food/food.dart';
import '../notifications/misc_repository.dart';

/// UC11 - Quản trị hệ thống (chỉ tài khoản system_role = admin).
class AdminService {
  AdminService(this._repo);
  final AdminRepository _repo;

  Future<Paged<User>> users({String? q, int page = 1}) => _repo.users(q: q, page: page);
  Future<void> setActive(User u, bool active) => _repo.updateUser(u.id, isActive: active);
  Future<void> setAdmin(User u, bool admin) => _repo.updateUser(u.id, systemRole: admin ? 'admin' : 'user');
  Future<Paged<AuditLog>> logs({String? action, String? source, int page = 1}) => _repo.logs(action: action, source: source, page: page);

  Future<List<NamedItem>> catalog(String kind) => _repo.catalog(kind);
  Future<void> createCatalog(String kind, String name) => _repo.createCatalog(kind, name.trim());
  Future<void> renameCatalog(String kind, String oldName, String newName) => _repo.renameCatalog(kind, oldName, newName.trim());
  Future<void> deleteCatalog(String kind, String name) => _repo.deleteCatalog(kind, name);
}