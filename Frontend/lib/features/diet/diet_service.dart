import 'diet.dart';
import 'diet_repository.dart';

/// Nghiệp vụ thực đơn đặc biệt. Đánh giá món do backend thực hiện theo luật của skill;
/// app chỉ chọn chế độ ăn và hiển thị.
class DietService {
  DietService(this._dietRepo);
  final DietRepository _dietRepo;

  List<DietType>? _dietTypesCache; 

  /// Danh mục chế độ ăn ít thay đổi (nằm trong file skill ở backend) => nhớ tạm trong phiên.
  Future<List<DietType>> dietTypes({bool refresh = false}) async {
    if (!refresh && _dietTypesCache != null) return _dietTypesCache!;
    return _dietTypesCache = await _dietRepo.dietTypes();
  }

  Future<DietType> guideline(String code) => _dietRepo.profile(code);
  Future<MyDiet> myDiet() => _dietRepo.me();

  Future<void> saveMyDiet(List<String> profiles, String note) {
    final n = note.trim();
    return _dietRepo.saveMe(profiles, n.isEmpty ? null : n);
  }

  Future<GroupDiets> groupDiets() => _dietRepo.groupDiets();

  /// Không chọn chế độ nào => backend dùng mọi chế độ ăn của gia đình.
  Future<DietEvaluation> evaluateRecipes(List<String> profiles) => _dietRepo.recipes(profiles);
}
