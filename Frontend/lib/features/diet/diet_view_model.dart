import '../../core/base_view_model.dart';
import 'diet.dart';
import 'diet_service.dart';

/// Màn hình thực đơn đặc biệt: danh mục chế độ ăn + chế độ ăn gia đình + món theo chế độ ăn.
class DietViewModel extends BaseViewModel {
  DietViewModel(this._service, {required this.hasGroup});
  final DietService _service;
  final bool hasGroup;

  List<DietProfile> profiles = [];
  FamilyDiets? family;
  DietEvaluation? evaluation;

  /// Chế độ ăn đang lọc món; mặc định là mọi chế độ ăn trong gia đình.
  List<String> selected = [];
  bool hideIncompatible = false;
  bool evaluating = false;
  String? evaluateError;

  List<DietRecipeEvaluation> get recipes =>
      (evaluation?.recipes ?? []).where((r) => !hideIncompatible || r.verdict != DietVerdict.avoid).toList();

  String nameOf(String code) => profiles.firstWhere((p) => p.code == code, orElse: () => DietProfile(code: code, name: code, kind: '', summary: '')).name;

  Future<void> load() => runLoad(() async {
    profiles = await _service.profiles();
    if (hasGroup) {
      family = await _service.familyDiets();
      selected = [...family!.profilesInUse];
      await _evaluate();
    }
  });

  Future<void> reloadFamily() async {
    if (!hasGroup) return;
    family = await _service.familyDiets();
    selected = [...family!.profilesInUse];
    notifyListeners();
    await _evaluate();
  }

  void toggleProfile(String code) {
    selected = selected.contains(code) ? (selected.where((c) => c != code).toList()) : [...selected, code];
    notifyListeners();
    _evaluate();
  }

  void toggleHide() {
    hideIncompatible = !hideIncompatible;
    notifyListeners();
  }

  Future<void> _evaluate() async {
    if (selected.isEmpty) {
      evaluation = null;
      notifyListeners();
      return;
    }
    evaluating = true;
    evaluateError = null;
    notifyListeners();
    try {
      evaluation = await _service.evaluateRecipes(selected);
    } catch (e) {
      evaluateError = e.toString();
    } finally {
      evaluating = false;
      notifyListeners();
    }
  }

  Future<void> retryEvaluate() => _evaluate();
}

/// Hướng dẫn chi tiết của một chế độ ăn.
class DietGuideViewModel extends BaseViewModel {
  DietGuideViewModel(this._service, this.code);
  final DietService _service;
  final String code;
  DietProfile? profile;

  Future<void> load() => runLoad(() async => profile = await _service.guideline(code));
}

/// Khai báo chế độ ăn của chính người dùng.
class MyDietViewModel extends BaseViewModel {
  MyDietViewModel(this._service);
  final DietService _service;

  List<DietProfile> profiles = [];
  List<String> selected = [];
  String note = '';

  Future<void> load() => runLoad(() async {
    profiles = await _service.profiles();
    final me = await _service.myDiet();
    selected = [...me.profiles];
    note = me.note ?? '';
  });

  void toggle(String code) {
    selected = selected.contains(code) ? selected.where((c) => c != code).toList() : [...selected, code];
    notifyListeners();
  }

  /// Trả true khi backend đã lưu (runAction trả null nếu lỗi).
  Future<bool> save(String note) => runSave(() async {
    await _service.saveMyDiet(selected, note);
    return true;
  });
}
