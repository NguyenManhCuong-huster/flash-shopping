import 'diet.dart';
import 'diet_repository.dart';

/// Nghiệp vụ thực đơn đặc biệt. Đánh giá món do backend thực hiện theo luật của skill;
/// app chỉ chọn chế độ ăn và hiển thị.
class DietService {
  DietService(this._repo);
  final DietRepository _repo;

  List<DietProfile>? _profilesCache;

  /// Danh mục chế độ ăn ít thay đổi (nằm trong file skill ở backend) => nhớ tạm trong phiên.
  Future<List<DietProfile>> profiles({bool refresh = false}) async {
    if (!refresh && _profilesCache != null) return _profilesCache!;
    return _profilesCache = await _repo.profiles();
  }

  Future<DietProfile> guideline(String code) => _repo.profile(code);
  Future<MyDiet> myDiet() => _repo.me();

  Future<void> saveMyDiet(List<String> profiles, String note) {
    final n = note.trim();
    return _repo.saveMe(profiles, n.isEmpty ? null : n);
  }

  Future<FamilyDiets> familyDiets() => _repo.family();

  /// Không chọn chế độ nào => backend dùng mọi chế độ ăn của gia đình.
  Future<DietEvaluation> evaluateRecipes(List<String> profiles) => _repo.recipes(profiles);
}
