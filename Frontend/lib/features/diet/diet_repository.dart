import '../../core/api_client.dart';
import '../../core/model_common.dart';
import 'diet.dart';

/// API thực đơn đặc biệt (skill "diet"): danh mục chế độ ăn, chế độ ăn của tôi / gia đình, đánh giá công thức.
class DietRepository {
  DietRepository(this._api);
  final ApiClient _api;

  Future<List<DietType>> dietTypes() async =>
      asList((await _api.get('/diet/profiles')).map['profiles']).map(DietType.fromJson).toList();

  Future<DietType> profile(String code) async =>
      DietType.fromJson(asJson((await _api.get('/diet/profiles/${Uri.encodeComponent(code)}')).map['profile']));

  Future<MyDiet> me() async => MyDiet.fromJson((await _api.get('/diet/me')).map);

  Future<void> saveMe(List<String> profiles, String? note) =>
      _api.put('/diet/me', data: {'profiles': profiles, 'note': note});

  Future<GroupDiets> groupDiets() async => GroupDiets.fromJson((await _api.get('/diet/group')).map);

  Future<DietEvaluation> recipes(List<String> profiles) async => DietEvaluation.fromJson(
    (await _api.get('/diet/recipes', query: {'profiles': profiles.isEmpty ? null : profiles.join(',')})).map,
  );
}
