import 'dart:async';
import 'food.dart';
import 'food_service.dart';
import '../../core/base_view_model.dart';

class FoodsViewModel extends BaseViewModel {
  FoodsViewModel(this._foodService);

  final FoodService _foodService;

  // =========================================================
  // 1. DỮ LIỆU DÙNG CHUNG
  // =========================================================

  List<NamedItem> categories = [];
  List<NamedItem> units = [];

  bool _metadataLoaded = false;

  Future<void> loadMetadata() async {
    if (_metadataLoaded) return;

    await runLoad(() async {
      final results = await Future.wait([
        _foodService.categories(),
        _foodService.units(),
      ]);

      categories = results[0];
      units = results[1];

      _metadataLoaded = true;
    });
  }

  // =========================================================
  // 2. TRANG DANH SÁCH THỰC PHẨM
  // =========================================================

  List<Food> foods = [];

  String query = '';
  NamedItem? category;

  int _page = 1;
  bool hasMore = false;

  Future<void> load() async {
    await loadMetadata();
    await search(query);
  }

  /// Tìm kiếm theo tên và danh mục
  Future<void> search(String q) => runLoad(() async {
    query = q.trim();
    _page = 1;

    final result = await _foodService.listFoods(
      q: query,
      categoryId: category?.id,
    );

    foods = result.items;
    hasMore = result.hasMore;
  });

  /// Lọc theo danh mục
  void setCategory(NamedItem? value) {
    category = value;
    search(query);
  }

  /// Tải thêm dữ liệu
  Future<void> loadMore() async {
    if (!hasMore || loading) return;

    final nextPage = _page + 1;

    final result = await _foodService.listFoods(
      q: query,
      categoryId: category?.id,
      page: nextPage,
    );

    _page = nextPage;
    foods = [...foods, ...result.items];
    hasMore = result.hasMore;

    notifyListeners();
  }

  // =========================================================
  // 3. FORM TẠO / CHỈNH SỬA THỰC PHẨM
  // =========================================================

  NamedItem? selectedCategory;
  NamedItem? selectedUnit;

  /// Khởi tạo dữ liệu cho form tạo hoặc chỉnh sửa
  Future<void> initForm({Food? food}) async {
    await loadMetadata();

    if (food == null) {
      // Mặc định khi tạo mới
      selectedCategory = _defaultCategory();
      selectedUnit = _defaultUnit();
    } else {
      // TODO: Gán danh mục và đơn vị từ food hiện tại
      // Cần dựa trên cấu trúc model Food của bạn.
    }

    notifyListeners();
  }

  NamedItem? _defaultCategory() {
    if (categories.isEmpty) return null;

    return categories.firstWhere(
      (item) => item.name.toLowerCase() == 'khác',
      orElse: () => categories.first,
    );
  }

  NamedItem? _defaultUnit() {
    if (units.isEmpty) return null;

    return units.firstWhere(
      (item) => item.name.toLowerCase() == 'g',
      orElse: () => units.first,
    );
  }

  void selectCategory(NamedItem value) {
    selectedCategory = value;
    notifyListeners();
  }

  void selectUnit(NamedItem value) {
    selectedUnit = value;
    notifyListeners();
  }

  /// Tạo mới thực phẩm
  Future<Food?> createFood(FoodSubmitData data) {
    return runSave(() async {
      final created = await _foodService.saveFood(
        name: data.name,
        category: data.category.name,
        unit: data.unit.name,
      );

      return created;
    });
  }

  /// Cập nhật thực phẩm
  Future<Food?> updateFood(FoodSubmitData data) {
    return runSave(() async {
      final updated = await _foodService.saveFood(
        food: data.existingFood,
        name: data.name,
        category: data.category.name,
        unit: data.unit.name,
      );

      return updated;
    });
  }

  /// Tự xác định tạo mới hay cập nhật
  Future<Food?> saveFood(FoodSubmitData data) {
    return data.existingFood == null ? createFood(data) : updateFood(data);
  }

  // =========================================================
  // 4. FOOD PICKER
  // =========================================================

  List<Food> pickerFoods = [];
  String pickerQuery = '';
  bool showCreateForm = false;

  Future<void> initPicker() async {
    await initForm();
    await searchPicker('');
  }

  /// Tìm kiếm thực phẩm trong picker
  Future<void> searchPicker(String q) => runLoad(() async {
    pickerQuery = q.trim();

    final result = await _foodService.listFoods(q: pickerQuery);

    pickerFoods = result.items;
  });

  void setShowCreateForm(bool value) {
    showCreateForm = value;
    notifyListeners();
  }

  /// Tạo nhanh thực phẩm từ picker
  /// Trả về Food để màn hình cha nhận kết quả.
  Future<Food?> quickCreateFood(FoodSubmitData data) {
    return runSave(() async {
      final created = await _foodService.saveFood(
        name: data.name,
        category: data.category.name,
        unit: data.unit.name,
      );

      if (created != null) {
        pickerFoods = [
          created,
          ...pickerFoods.where((food) => food.id != created.id),
        ];
      }

      notifyListeners();
      return created;
    });
  }

  // =========================================================
  // 5. XÓA THỰC PHẨM
  // =========================================================

  Future<void> deleteFood(Food food) => runSave(() async {
    await _foodService.deleteFood(food);

    foods.removeWhere((item) => item.id == food.id);
    pickerFoods.removeWhere((item) => item.id == food.id);

    notifyListeners();
  });
}
