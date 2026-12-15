import '../../core/api_client.dart';
import '../../core/model_common.dart';
import 'diet.dart';

/// API thực đơn đặc biệt (skill "diet"): danh mục chế độ ăn, chế độ ăn của tôi / gia đình, đánh giá công thức.
class DietRepository {
  DietRepository(this._api);
  final ApiClient _api;

  Future<List<DietProfile>> profiles() async =>
      asList((await _api.get('/diet/profiles')).map['profiles']).map(DietProfile.fromJson).toList();

  Future<DietProfile> profile(String code) async =>
      DietProfile.fromJson(asJson((await _api.get('/diet/profiles/${Uri.encodeComponent(code)}')).map['profile']));

  Future<MyDiet> me() async => MyDiet.fromJson((await _api.get('/diet/me')).map);

  Future<void> saveMe(List<String> profiles, String? note) =>
      _api.put('/diet/me', data: {'profiles': profiles, 'note': note});

  Future<FamilyDiets> family() async => FamilyDiets.fromJson((await _api.get('/diet/family')).map);

  Future<DietEvaluation> recipes(List<String> profiles) async => DietEvaluation.fromJson(
    (await _api.get('/diet/recipes', query: {'profiles': profiles.isEmpty ? null : profiles.join(',')})).map,
  );
}
