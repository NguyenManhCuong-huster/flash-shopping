import 'dart:async';
import 'food.dart';
import 'food_service.dart';
import '../../core/base_view_model.dart';

class FoodsViewModel extends BaseViewModel {
  FoodsViewModel(this._foodService);
  final FoodService _foodService;
  List<NamedItem> categories = [];
  List<NamedItem> units = [];

  Future<void> _ensureMetadata() async {
    final results = await Future.wait([
      _foodService.categories(),
      _foodService.units(),
    ]);
    categories = results[0];
    units = results[1];
  }

  Future<void> loadMetadata({bool refresh = false}) => runLoad(() async {
    if (refresh) {
      final results = await Future.wait([
        _foodService.categories(refresh: true),
        _foodService.units(refresh: true),
      ]);
      categories = results[0];
      units = results[1];
    } else {
      await _ensureMetadata();
    }
  });

  // =========================================================
  // 2. TRANG DANH SÁCH THỰC PHẨM
  // =========================================================

  List<Food> foods = [];
  String query = '';
  NamedItem? category;
  int _page = 1;
  bool hasMore = false;

  Future<void> _fetchData() async {
    _page = 1;
    final result = await _foodService.listFoods(
      q: query,
      categoryId: category?.id,
    );
    foods = result.items;
    hasMore = result.hasMore;
  }

  Future<void> load() => runLoad(() async {
    await _ensureMetadata();
    await _fetchData();
  });

  /// Làm mới danh sách âm thầm (dùng cho RefreshIndicator, không chớp loading)
  Future<void> refresh() async {
    try {
      await _fetchData();
      notifyListeners();
    } catch (_) {}
  }

  /// Tìm kiếm theo tên và danh mục
  Future<void> search(String q) => runLoad(() async {
    query = q.trim();
    await _fetchData();
  });

  /// Lọc theo danh mục
  void setCategory(NamedItem? value) {
    category = value;
    notifyListeners();
    search(query);
  }

  /// Tải thêm dữ liệu phân trang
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
      selectedCategory = _findDefault(categories, 'khác');
      selectedUnit = _findDefault(units, 'g');
    } else {
      selectedCategory = categories.firstWhere(
        (item) => item.id == food.category.id,
        orElse: () => food.category,
      );
      selectedUnit = units.firstWhere(
        (item) => item.id == food.unit.id,
        orElse: () => food.unit,
      );
    }

    notifyListeners();
  }

  NamedItem? _findDefault(List<NamedItem> items, String targetName) {
    if (items.isEmpty) return null;
    return items.firstWhere(
      (item) => item.name.toLowerCase() == targetName,
      orElse: () => items.first,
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

  /// Tạo mới hoặc cập nhật thực phẩm (dùng chung 1 hàm saveFood của FoodService)
  Future<Food?> saveFood(FoodSubmitData data) => runSave(() async {
    final saved = await _foodService.saveFood(
      food: data.existingFood,
      name: data.name,
      category: data.category.name,
      unit: data.unit.name,
    );

    // Đồng bộ nhanh danh sách hiện tại
    if (data.existingFood == null) {
      foods = [saved, ...foods.where((f) => f.id != saved.id)];
    } else {
      foods = foods.map((f) => f.id == saved.id ? saved : f).toList();
    }

    notifyListeners();
    return saved;
  });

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
  Future<Food?> quickCreateFood(FoodSubmitData data) => runSave(() async {
    final created = await _foodService.saveFood(
      name: data.name,
      category: data.category.name,
      unit: data.unit.name,
    );

    pickerFoods = [
      created,
      ...pickerFoods.where((food) => food.id != created.id),
    ];
    foods = [
      created,
      ...foods.where((food) => food.id != created.id),
    ];

    notifyListeners();
    return created;
  });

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