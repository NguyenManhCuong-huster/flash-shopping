import '../../core/model_common.dart';
import 'food.dart';
import 'food_repository.dart';
import '../../core/utils/validators.dart';

/// Thực phẩm + tủ lạnh (UC05). Lưu đệm danh mục/đơn vị vì ít thay đổi.
class FoodService {
  FoodService(this._repo);
  final FoodRepository _repo;

  List<NamedItem>? _categories;
  List<NamedItem>? _units;

  Future<List<NamedItem>> categories({bool refresh = false}) async =>
      (!refresh && _categories != null)
      ? _categories!
      : (_categories = (await _repo.categories()).toList());
  Future<List<NamedItem>> units({bool refresh = false}) async =>
      (!refresh && _units != null)
      ? _units!
      : (_units = (await _repo.units()).toList());

  Future<Paged<Food>> listFoods({String? q, int? categoryId, int page = 1}) =>
      _repo.foods(q: q, categoryId: categoryId, page: page);
  Future<Food> getFood(int id) => _repo.food(id);

  Future<Food> saveFood({
    Food? food,
    required String name,
    required String category,
    required String unit,
  }) {
    if (food == null) {
      return _repo.createFood(
        name: name.trim(),
        category: category,
        unit: unit,
      );
    }
    return _repo.updateFood(
      name: food.name,
      newName: (name.trim() != food.name) ? name.trim() : null,
      newCategory: category != food.category.name ? category : null,
      newUnit: unit != food.unit.name ? unit : null,
    );
  }

  Future<void> deleteFood(Food food) => _repo.deleteFood(food.name);
}
