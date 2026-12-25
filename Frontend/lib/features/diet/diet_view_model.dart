import '../../core/base_view_model.dart';
import 'diet.dart';
import 'diet_service.dart';

/// Hướng dẫn chi tiết của một chế độ ăn.
class DietDetailViewModel extends BaseViewModel {
  DietDetailViewModel(this._service, this.code);
  final DietService _service;
  final String code;
  DietType? dietType;

  Future<void> load() =>
      runLoad(() async => dietType = await _service.guideline(code));
}

/// Khai báo chế độ ăn của chính người dùng & xem danh mục chế độ ăn hỗ trợ.
class MyDietViewModel extends BaseViewModel {
  MyDietViewModel(this._service);
  final DietService _service;

  List<DietType> dietTypes = [];
  List<String> selected = [];
  String note = '';

  Future<void> _fetchData() async {
    dietTypes = await _service.dietTypes();
    final me = await _service.myDiet();
    selected = [...me.profiles];
    note = me.note ?? '';
  }

  Future<void> load() => runLoad(_fetchData);

  void toggle(String code) {
    selected = selected.contains(code)
        ? selected.where((c) => c != code).toList()
        : [...selected, code];
    notifyListeners();
  }

  /// Trả true khi backend đã lưu (runAction trả null nếu lỗi).
  Future<bool> save(String note) => runSave(() async {
    await _service.saveMyDiet(selected, note);
    return true;
  });
}
