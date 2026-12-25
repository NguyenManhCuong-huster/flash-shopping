import 'dart:io';

import '../../core/model_common.dart';
import 'food.dart';
import '../../core/api_client.dart';

/// Thực phẩm, danh mục, đơn vị và tủ lạnh (UC05).
class FoodRepository {
  FoodRepository(this._api);
  final ApiClient _api;

  // ---------- Danh mục, đơn vị ----------
  Future<List<NamedItem>> categories() async =>
      asList((await _api.get('/food/category')).map['categories']).map(NamedItem.fromJson).toList();
  Future<List<NamedItem>> units() async => asList((await _api.get('/food/unit')).map['units']).map(NamedItem.fromJson).toList();

  // ---------- Thực phẩm ----------
  Future<Paged<Food>> foods({String? q, int? categoryId, int page = 1}) async {
    final r = await _api.get('/food', query: {'q': q, 'categoryId': categoryId, 'page': page, 'limit': 50});
    return Paged.fromJson(r.map, 'foods', Food.fromJson);
  }
  Future<Food> food(int id) async {
    final r = await _api.get('/food/$id');
    return Food.fromJson(asJson(r.map['food']));
  }

  Future<Food> createFood({required String name, required String category, required String unit, File? image}) async {
    final r = await _api.multipart('POST', '/food', {'name': name, 'foodCategoryName': category, 'unitName': unit}, image);
    return Food.fromJson(asJson(r.map['food']));
  }

  Future<Food> updateFood({required String name, String? newName, String? newCategory, String? newUnit, File? image}) async {
    final r = await _api.multipart('PUT', '/food', {'name': name, 'newName': newName, 'newCategory': newCategory, 'newUnit': newUnit}, image);
    return Food.fromJson(asJson(r.map['food']));
  }

  Future<void> deleteFood(String name) => _api.delete('/food', data: {'name': name});
}
